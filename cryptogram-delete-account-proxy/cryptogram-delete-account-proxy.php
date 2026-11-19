<?php
/**
 * Plugin Name: Cryptogram Delete Account Proxy
 * Plugin URI:  https://phillywebradio.com/
 * Description: Adds a WordPress REST proxy endpoint at /wp-json/custom/v1/delete-account, exposes a backend settings page, and provides a Cryptogram account deletion shortcode.
 * Version: 1.1.0
 * Author: Cryptogram App
 * Author URI: https://phillywebradio.com/
 * License: GPLv2 or later
 * Text Domain: cryptogram-delete-account-proxy
 */

if (!defined('ABSPATH')) {
    exit;
}

define('CRYPTOGRAM_PROXY_OPTION_KEY', 'cryptogram_proxy_backend_url');

add_action('rest_api_init', function () {
    register_rest_route('custom/v1', '/delete-account', array(
        'methods' => 'POST',
        'callback' => 'cryptogram_proxy_delete_account',
        'permission_callback' => '__return_true',
    ));
});

add_action('admin_menu', function () {
    add_options_page(
        'Cryptogram Proxy Settings',
        'Cryptogram Proxy',
        'manage_options',
        'cryptogram-proxy-settings',
        'cryptogram_proxy_options_page'
    );
});

add_action('admin_init', function () {
    register_setting('cryptogram_proxy_options', CRYPTOGRAM_PROXY_OPTION_KEY, array(
        'type' => 'string',
        'sanitize_callback' => 'esc_url_raw',
        'default' => '',
    ));
});

function cryptogram_proxy_options_page() {
    if (!current_user_can('manage_options')) {
        wp_die(__('You do not have sufficient permissions to access this page.'));
    }

    $backend_url = get_option(CRYPTOGRAM_PROXY_OPTION_KEY, '');
    ?>
    <div class="wrap">
        <h1>Cryptogram Delete Account Proxy</h1>
        <form method="post" action="options.php">
            <?php settings_fields('cryptogram_proxy_options'); ?>
            <?php do_settings_sections('cryptogram_proxy_options'); ?>
            <table class="form-table">
                <tr valign="top">
                    <th scope="row"><label for="cryptogram_proxy_backend_url">Backend URL</label></th>
                    <td>
                        <input type="url" id="cryptogram_proxy_backend_url" name="cryptogram_proxy_backend_url" value="<?php echo esc_attr($backend_url); ?>" class="regular-text" required />
                        <p class="description">Enter the public URL of the Cryptogram backend, for example <code>https://api.your-backend.com</code>.</p>
                    </td>
                </tr>
            </table>
            <?php submit_button(); ?>
        </form>
        <h2>Usage</h2>
        <p>Send POST requests to <code>/wp-json/custom/v1/delete-account</code> with the Firebase ID token in the <code>Authorization: Bearer &lt;idToken&gt;</code> header.</p>
        <p>The proxy forwards the request to the backend endpoint <code>/request-data-deletion-user</code>.</p>

        <h2>Live Test Example</h2>
        <p>Use this example to verify the proxy route from WordPress before wiring the frontend form.</p>
        <div style="background:#fff; padding:16px; border-radius:8px; border:1px solid #dedede;">
            <strong>Endpoint URL</strong>
            <pre style="background:#f6f8fa; padding:12px; border-radius:6px;"><code><?php echo esc_url_raw(rest_url('custom/v1/delete-account')); ?></code></pre>

            <strong>Required headers</strong>
            <ul>
                <li><code>Content-Type: application/json</code></li>
                <li><code>Authorization: Bearer &lt;Firebase ID token&gt;</code></li>
            </ul>

            <strong>Request body</strong>
            <pre style="background:#f6f8fa; padding:12px; border-radius:6px;"><code>{
  "dry_run": true
}</code></pre>

            <strong>cURL example</strong>
            <pre style="background:#f6f8fa; padding:12px; border-radius:6px;"><code>curl -X POST "<?php echo esc_url_raw(rest_url('custom/v1/delete-account')); ?>" \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer YOUR_FIREBASE_ID_TOKEN" \
  -d '{"dry_run": true}'</code></pre>

            <strong>JavaScript fetch example</strong>
            <pre style="background:#f6f8fa; padding:12px; border-radius:6px;"><code>fetch('<?php echo esc_url_raw(rest_url('custom/v1/delete-account')); ?>', {
  method: 'POST',
  headers: {
    'Content-Type': 'application/json',
    'Authorization': 'Bearer YOUR_FIREBASE_ID_TOKEN',
  },
  body: JSON.stringify({ dry_run: true }),
})
  .then(r => r.json())
  .then(console.log);
</code></pre>
        </div>
    </div>
    <?php
}

function cryptogram_proxy_delete_account($request) {
    $backend_url = get_option(CRYPTOGRAM_PROXY_OPTION_KEY, '');
    if (empty($backend_url)) {
        return new WP_REST_Response(array(
            'error' => 'backend_url_missing',
            'message' => 'Cryptogram backend URL is not configured. Please set it in the Cryptogram Proxy settings.',
        ), 500);
    }

    $headers = $request->get_headers();
    $auth_header = '';
    if (!empty($headers['authorization'][0])) {
        $auth_header = $headers['authorization'][0];
    }

    $body = $request->get_body();
    $backend_url = untrailingslashit($backend_url) . '/request-data-deletion-user';

    $args = array(
        'headers' => array(
            'Content-Type' => 'application/json',
            'Authorization' => $auth_header,
        ),
        'body'    => $body,
        'timeout' => 30,
    );

    $response = wp_remote_post($backend_url, $args);

    if (is_wp_error($response)) {
        return new WP_REST_Response(array(
            'error' => 'proxy_failed',
            'message' => $response->get_error_message(),
        ), 502);
    }

    $status_code = wp_remote_retrieve_response_code($response);
    $response_body = wp_remote_retrieve_body($response);
    $decoded = json_decode($response_body, true);

    if ($decoded !== null) {
        return new WP_REST_Response($decoded, $status_code);
    }

    return new WP_REST_Response(array('response' => $response_body), $status_code);
}

// Shortcode: Account Deletion Form
add_shortcode('cryptogram_account_deletion', 'cryptogram_account_deletion_shortcode');

function cryptogram_account_deletion_shortcode($atts) {
    $atts = shortcode_atts(array(
        'backend_url' => '',
        'firebase_api_key' => '',
        'firebase_auth_domain' => '',
        'firebase_project_id' => '',
        'firebase_app_id' => '',
    ), $atts, 'cryptogram_account_deletion');

    $backend_url = trim($atts['backend_url']);
    if (empty($backend_url)) {
        $backend_url = home_url('/wp-json/custom/v1/delete-account');
    }

    if (empty($atts['firebase_api_key']) || empty($atts['firebase_auth_domain']) || empty($atts['firebase_project_id']) || empty($atts['firebase_app_id'])) {
        return '<p style="color: red;">Error: Missing required Firebase configuration attributes. Please provide firebase_api_key, firebase_auth_domain, firebase_project_id, and firebase_app_id.</p>';
    }

    ob_start(); ?>
    <div id="cryptogram-deletion-container">
        <style>
            #cryptogram-deletion-form {
                max-width: 432px;
                margin: 20px auto;
                padding: 24px;
                background: rgba(255,255,255,0.04);
                border-radius: 12px;
                border: 1px solid rgba(255,255,255,0.06);
            }
            #cryptogram-deletion-form label {
                display: block;
                color: rgba(255,255,255,0.8);
                margin-bottom: 4px;
                font-weight: 600;
            }
            #cryptogram-deletion-form input {
                width: 100%;
                padding: 10px 14px;
                margin-bottom: 12px;
                border: 1px solid rgba(255,255,255,0.12);
                border-radius: 8px;
                background: rgba(255,255,255,0.06);
                color: #ffffff;
                box-sizing: border-box;
            }
            #cryptogram-deletion-form button {
                background: #e84040;
                color: #fff;
                border: none;
                padding: 12px 28px;
                border-radius: 30px;
                font-size: 16px;
                font-weight: 700;
                cursor: pointer;
                width: 100%;
                transition: background 0.2s ease;
            }
            #cryptogram-deletion-form button:hover {
                background: #d63030;
            }
            #deletion-message {
                text-align: center;
                margin-top: 12px;
                font-weight: 600;
                padding: 10px;
                border-radius: 8px;
            }
            #deletion-message.error {
                color: #e84040;
                background: rgba(232, 64, 64, 0.08);
            }
            #deletion-message.success {
                color: #4caf50;
                background: rgba(76, 175, 80, 0.08);
            }
            #deletion-message.info {
                color: #ffaa00;
                background: rgba(255, 170, 0, 0.08);
            }
        </style>

        <div id="deletion-message" style="display:none;"></div>

        <form id="cryptogram-deletion-form">
            <label for="deletion-email">Email</label>
            <input type="email" id="deletion-email" placeholder="you@example.com" required>

            <label for="deletion-password">Password</label>
            <input type="password" id="deletion-password" placeholder="Enter your password" required>

            <button type="submit" id="delete-button">Delete My Account</button>
        </form>

        <p style="text-align:center; font-size:12px; color:rgba(255,255,255,0.3); margin-top:12px;">
            ⚠️ This action is permanent and cannot be undone.
        </p>
    </div>

    <script>
        (function() {
            const backendUrl = "<?php echo esc_js($backend_url); ?>";
            const apiKey = "<?php echo esc_js($atts['firebase_api_key']); ?>";
            const authDomain = "<?php echo esc_js($atts['firebase_auth_domain']); ?>";
            const projectId = "<?php echo esc_js($atts['firebase_project_id']); ?>";
            const appId = "<?php echo esc_js($atts['firebase_app_id']); ?>";

            const messageEl = document.getElementById('deletion-message');
            const form = document.getElementById('cryptogram-deletion-form');
            const submitBtn = document.getElementById('delete-button');

            function showMessage(message, type = 'info') {
                messageEl.textContent = message;
                messageEl.className = type;
                messageEl.style.display = 'block';
            }

            function clearMessage() {
                messageEl.textContent = '';
                messageEl.className = '';
                messageEl.style.display = 'none';
            }

            function loadFirebaseSDK() {
                if (typeof firebase !== 'undefined') return Promise.resolve();

                return new Promise((resolve, reject) => {
                    const appScript = document.createElement('script');
                    appScript.src = 'https://www.gstatic.com/firebasejs/9.21.0/firebase-app-compat.js';
                    appScript.onload = () => {
                        const authScript = document.createElement('script');
                        authScript.src = 'https://www.gstatic.com/firebasejs/9.21.0/firebase-auth-compat.js';
                        authScript.onload = () => resolve();
                        authScript.onerror = () => reject(new Error('Failed to load Firebase Auth'));
                        document.head.appendChild(authScript);
                    };
                    appScript.onerror = () => reject(new Error('Failed to load Firebase App'));
                    document.head.appendChild(appScript);
                });
            }

            async function initializeFirebase() {
                try {
                    await loadFirebaseSDK();

                    if (!firebase.apps.length) {
                        const config = {
                            apiKey: apiKey,
                            authDomain: authDomain,
                            projectId: projectId,
                            appId: appId,
                        };
                        firebase.initializeApp(config);
                    }
                    return firebase.auth();
                } catch (err) {
                    console.error('Firebase init error:', err);
                    throw new Error('Failed to initialize Firebase. Please check your configuration.');
                }
            }

            form.addEventListener('submit', async function(e) {
                e.preventDefault();
                clearMessage();

                const email = document.getElementById('deletion-email').value.trim();
                const password = document.getElementById('deletion-password').value;

                if (!email || !password) {
                    showMessage('Please enter both email and password.', 'error');
                    return;
                }

                submitBtn.disabled = true;
                submitBtn.textContent = 'Processing...';
                showMessage('Checking your credentials...', 'info');

                try {
                    const auth = await initializeFirebase();
                    showMessage('Signing in to verify your account...', 'info');

                    let userCredential;
                    try {
                        userCredential = await auth.signInWithEmailAndPassword(email, password);
                    } catch (authError) {
                        let errorMessage = 'Authentication failed. ';
                        switch (authError.code) {
                            case 'auth/user-not-found':
                                errorMessage += 'No account found with this email address. Please check your email or create an account first.';
                                break;
                            case 'auth/wrong-password':
                                errorMessage += 'Incorrect password. Please try again.';
                                break;
                            case 'auth/invalid-email':
                                errorMessage += 'Invalid email format. Please enter a valid email address.';
                                break;
                            case 'auth/too-many-requests':
                                errorMessage += 'Too many failed attempts. Please try again later.';
                                break;
                            default:
                                errorMessage += authError.message || 'Please try again.';
                        }
                        showMessage(errorMessage, 'error');
                        submitBtn.disabled = false;
                        submitBtn.textContent = 'Delete My Account';
                        return;
                    }

                    const idToken = await userCredential.user.getIdToken();
                    showMessage('Sending deletion request...', 'info');

                    const response = await fetch(backendUrl, {
                        method: 'POST',
                        headers: {
                            'Content-Type': 'application/json',
                            'Authorization': `Bearer ${idToken}`,
                        },
                        body: JSON.stringify({ dry_run: false }),
                    });

                    const result = await response.json();

                    if (response.ok && result.success) {
                        showMessage('✅ ' + (result.message || 'Your account has been deleted successfully.'), 'success');
                        form.style.display = 'none';

                        setTimeout(() => {
                            window.location.href = '/deletion-confirmed/';
                        }, 3000);
                    } else {
                        showMessage('❌ ' + (result.message || 'Deletion failed. Please try again or contact support.'), 'error');
                        submitBtn.disabled = false;
                        submitBtn.textContent = 'Delete My Account';
                    }

                } catch (err) {
                    console.error('Deletion error:', err);
                    if (err.message && err.message.includes('NetworkError')) {
                        showMessage('❌ Network error. Please check your internet connection and try again.', 'error');
                    } else {
                        showMessage('❌ An error occurred: ' + (err.message || 'Please try again.'), 'error');
                    }
                    submitBtn.disabled = false;
                    submitBtn.textContent = 'Delete My Account';
                }
            });

            document.querySelectorAll('#cryptogram-deletion-form input').forEach(input => {
                input.addEventListener('input', clearMessage);
            });

            console.log('🔐 Cryptogram Account Deletion form loaded successfully.');
        })();
    </script>
    <?php
    return ob_get_clean();
}

add_shortcode('cryptogram_deletion_confirmed', 'cryptogram_deletion_confirmed_shortcode');

function cryptogram_deletion_confirmed_shortcode() {
    ob_start(); ?>
    <div style="max-width:432px; margin:20px auto; padding:24px; text-align:center; background:rgba(255,255,255,0.04); border-radius:12px; border:1px solid rgba(255,255,255,0.06);">
        <h2 style="color:#ffffff;">Account Deleted</h2>
        <p style="color:rgba(255,255,255,0.6);">Your account has been successfully deleted. All associated data has been removed.</p>
        <p style="color:rgba(255,255,255,0.4); font-size:14px;">Thank you for using Cryptogram.</p>
        <a href="<?php echo esc_url(home_url()); ?>" style="display:inline-block; margin-top:16px; background:#4a90d9; color:#fff; padding:10px 24px; border-radius:30px; text-decoration:none;">Return Home</a>
    </div>
    <?php
    return ob_get_clean();
}
