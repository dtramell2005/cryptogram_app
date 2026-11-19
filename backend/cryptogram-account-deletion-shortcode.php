<?php
/**
 * Plugin Name: Cryptogram Account Deletion Shortcode
 * Description: Provides a reusable shortcode for authenticated account deletion using Firebase ID tokens and the Cryptogram backend.
 * Version: 1.0.0
 * Author: Cryptogram App
 */

function cryptogram_account_deletion_enqueue_scripts() {
    wp_enqueue_script('firebase-app', 'https://www.gstatic.com/firebasejs/10.11.0/firebase-app-compat.js', array(), null, true);
    wp_enqueue_script('firebase-auth', 'https://www.gstatic.com/firebasejs/10.11.0/firebase-auth-compat.js', array('firebase-app'), null, true);
    wp_enqueue_script('cryptogram-account-deletion', plugin_dir_url(__FILE__) . 'cryptogram-account-deletion.js', array('firebase-auth'), '1.0.0', true);
}
add_action('wp_enqueue_scripts', 'cryptogram_account_deletion_enqueue_scripts');

function cryptogram_account_deletion_shortcode($atts) {
    $atts = shortcode_atts(array(
        'backend_url' => 'https://your-backend-domain.com',
        'firebase_api_key' => '',
        'firebase_auth_domain' => '',
        'firebase_project_id' => '',
        'firebase_app_id' => '',
    ), $atts, 'cryptogram_account_deletion');

    $config = array(
        'backendUrl' => $atts['backend_url'],
        'firebaseConfig' => array(
            'apiKey' => $atts['firebase_api_key'],
            'authDomain' => $atts['firebase_auth_domain'],
            'projectId' => $atts['firebase_project_id'],
            'appId' => $atts['firebase_app_id'],
        ),
    );

    wp_localize_script('cryptogram-account-deletion', 'CryptogramDeletionConfig', $config);

    ob_start();
    ?>
    <div id="cryptogram-account-deletion-widget">
        <div id="cad-signed-out-message" style="display:none;">
            <p>Please sign in to delete your account.</p>
        </div>

        <div id="cad-signed-in-message" style="display:none;">
            <p>You are signed in as <strong id="cad-user-email"></strong>.</p>
            <button id="cad-start-button" class="button">Request Account Deletion</button>
        </div>

        <div id="cad-confirmation-message" style="display:none; margin-top: 16px;">
            <p>Are you sure you want to delete your account? This action cannot be undone.</p>
            <button id="cad-confirm-button" class="button button-danger">Yes, delete my account</button>
            <button id="cad-cancel-button" class="button">Cancel</button>
        </div>

        <div id="cad-status-message" style="display:none; color: #0a0; margin-top: 16px;"></div>
        <div id="cad-error-message" style="display:none; color: #d00; margin-top: 16px;"></div>
    </div>
    <?php
    return ob_get_clean();
}
add_shortcode('cryptogram_account_deletion', 'cryptogram_account_deletion_shortcode');

function cryptogram_account_deletion_confirmed_shortcode($atts) {
    ob_start();
    ?>
    <div id="cryptogram-account-deletion-confirmed" style="padding: 24px; border: 1px solid #ddd; background: #f8f8f8; border-radius: 8px;">
        <h2>Account Deletion Confirmed</h2>
        <p>Thank you. Your account deletion request has been received and is being processed.</p>
        <p>If you have any questions, please contact support.</p>
    </div>
    <?php
    return ob_get_clean();
}
add_shortcode('cryptogram_deletion_confirmed', 'cryptogram_account_deletion_confirmed_shortcode');
