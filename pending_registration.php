<?php
/**
 * Plugin Name: Pending Registrations API
 * Description: Maneja registros pendientes desde Flutter y crea usuarios en WordPress solo al ser aprobados.
 * Author: Tu Nombre
 * Version: 1.0.0
 */

if ( ! defined( 'ABSPATH' ) ) {
    exit; // Seguridad
}

/**
 * 1) Custom Post Type: pending_user
 *    Solo visible en el admin, no público.
 */
add_action( 'init', function () {
    register_post_type( 'pending_user', [
        'label'           => 'Registros Pendientes',
        'labels'          => [
            'name'          => 'Registros Pendientes',
            'singular_name' => 'Registro Pendiente',
            'add_new_item'  => 'Agregar Registro Pendiente',
            'edit_item'     => 'Editar Registro Pendiente',
        ],
        'public'          => false,
        'show_ui'         => true,     // Aparece en el menú del admin
        'show_in_menu'    => true,
        'supports'        => [ 'title' ],
        'capability_type' => 'post',
        'map_meta_cap'    => true,
    ] );
} );

/**
 * 2) Registrar endpoints REST
 */
add_action( 'rest_api_init', function () {

    // Endpoint público para solicitar registro
    register_rest_route( 'myapp/v1', '/register', [
        'methods'             => 'POST',
        'callback'            => 'myapp_handle_register_request',
        'permission_callback' => '__return_true', // público (podés endurecerlo después)
    ] );

    // Endpoint para aprobar un registro y crear usuario
    register_rest_route( 'myapp/v1', '/approve/(?P<id>\d+)', [
        'methods'             => 'POST',
        'callback'            => 'myapp_handle_approve_request',
        'permission_callback' => function () {
            // Solo administradores (o roles con capacidad para crear usuarios)
            return current_user_can( 'create_users' );
        },
        'args'                => [
            'id' => [
                'validate_callback' => 'is_numeric',
            ],
        ],
    ] );
} );

/**
 * 3) Handler: crear registro pendiente
 *    URL: POST /wp-json/myapp/v1/register
 *    Body JSON esperado:
 *    {
 *      "name":  "Juan Perez",
 *      "email": "juan@example.com",
 *      "notes": "algún comentario opcional"
 *    }
 */
function myapp_handle_register_request( WP_REST_Request $request ) {

    $params = $request->get_json_params();

    $name  = isset( $params['name'] ) ? sanitize_text_field( $params['name'] ) : '';
    $email = isset( $params['email'] ) ? sanitize_email( $params['email'] ) : '';
    $notes = isset( $params['notes'] ) ? sanitize_textarea_field( $params['notes'] ) : '';

    if ( empty( $name ) || empty( $email ) ) {
        return new WP_REST_Response(
            [ 'message' => 'Nombre y email son obligatorios.' ],
            400
        );
    }

    if ( ! is_email( $email ) ) {
        return new WP_REST_Response(
            [ 'message' => 'Email inválido.' ],
            400
        );
    }

    // Comprobar si ya existe usuario con ese email
    if ( email_exists( $email ) ) {
        return new WP_REST_Response(
            [ 'message' => 'Ya existe un usuario registrado con ese email.' ],
            409
        );
    }

    // También podemos chequear si ya hay un pending_user con el mismo email
    $existing = get_posts( [
        'post_type'      => 'pending_user',
        'meta_key'       => 'email',
        'meta_value'     => $email,
        'posts_per_page' => 1,
        'post_status'    => [ 'pending', 'publish', 'draft' ],
        'fields'         => 'ids',
    ] );

    if ( ! empty( $existing ) ) {
        return new WP_REST_Response(
            [ 'message' => 'Ya existe una solicitud pendiente con ese email.' ],
            409
        );
    }

    // Crear el "registro pendiente"
    $post_id = wp_insert_post( [
        'post_type'   => 'pending_user',
        'post_title'  => $name . ' (' . $email . ')',
        'post_status' => 'pending', // estado pendiente
    ] );

    if ( is_wp_error( $post_id ) ) {
        return new WP_REST_Response(
            [ 'message' => 'Error al crear el registro pendiente.' ],
            500
        );
    }

    // Guardar datos en meta
    update_post_meta( $post_id, 'name', $name );
    update_post_meta( $post_id, 'email', $email );
    if ( ! empty( $notes ) ) {
        update_post_meta( $post_id, 'notes', $notes );
    }

    return new WP_REST_Response(
        [
            'message'      => 'Solicitud registrada. Será revisada y aprobada manualmente.',
            'pending_id'   => $post_id,
            'status'       => 'pending',
        ],
        200
    );
}

/**
 * 4) Handler: aprobar registro y crear usuario en WordPress
 *    URL: POST /wp-json/myapp/v1/approve/{id}
 *
 *    - Solo para admins (permission_callback arriba).
 *    - Crea usuario real de WP a partir del pending_user.
 *    - Genera un password random y envía email de notificación.
 */
function myapp_handle_approve_request( WP_REST_Request $request ) {

    $id = (int) $request['id'];

    $post = get_post( $id );

    if ( ! $post || $post->post_type !== 'pending_user' ) {
        return new WP_REST_Response(
            [ 'message' => 'Registro pendiente no encontrado.' ],
            404
        );
    }

    $email = get_post_meta( $id, 'email', true );
    $name  = get_post_meta( $id, 'name', true );

    if ( empty( $email ) || ! is_email( $email ) ) {
        return new WP_REST_Response(
            [ 'message' => 'El registro no tiene un email válido.' ],
            400
        );
    }

    // Evitar duplicados si ya se creó un usuario después
    if ( email_exists( $email ) ) {
        return new WP_REST_Response(
            [ 'message' => 'Ya existe un usuario con ese email. No se crea otro.' ],
            409
        );
    }

    // Crear username basado en el email
    $username_base = sanitize_user( current( explode( '@', $email ) ), true );
    if ( empty( $username_base ) ) {
        $username_base = 'user';
    }

    $username = $username_base;
    $i        = 1;
    while ( username_exists( $username ) ) {
        $username = $username_base . $i;
        $i++;
    }

    // Generar password random (puedes cambiar esto si quieres otro flujo)
    $password = wp_generate_password( 12, true );

    $user_data = [
        'user_login' => $username,
        'user_email' => $email,
        'user_pass'  => $password,
        'display_name' => $name,
        'role'         => 'subscriber', // o el rol que corresponda en tu sitio
    ];

    $user_id = wp_insert_user( $user_data );

    if ( is_wp_error( $user_id ) ) {
        return new WP_REST_Response(
            [
                'message' => 'Error al crear el usuario.',
                'error'   => $user_id->get_error_message(),
            ],
            500
        );
    }

    // Marcar el pending_user como aprobado
    wp_update_post( [
        'ID'          => $id,
        'post_status' => 'publish',
    ] );

    update_post_meta( $id, 'approved_user_id', $user_id );
    update_post_meta( $id, 'approved_at', current_time( 'mysql' ) );
    update_post_meta( $id, 'approved_by', get_current_user_id() );

    // Enviar email al usuario con sus credenciales o link de reset
    // (Este comportamiento depende de tu versión de WP; ajusta según necesites)
    wp_new_user_notification( $user_id, null, 'user' );

    return new WP_REST_Response(
        [
            'message'   => 'Usuario creado y registro aprobado.',
            'user_id'   => $user_id,
            'username'  => $username,
            'email'     => $email,
            'pending_id'=> $id,
        ],
        200
    );
}
