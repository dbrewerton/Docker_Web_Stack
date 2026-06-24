<?php
define('DB_NAME', 'wordpress_prod');
define('DB_USER', 'wp_user');
define('DB_PASSWORD', 'ABsbJLdb@09261971!!');
define('DB_HOST', 'master-db:3306');
define('DB_CHARSET', 'utf8');
define('DB_COLLATE', '');

$table_prefix = 'wp_';

define('WP_DEBUG', false);

// Forces WordPress to completely bypass the local socket lookup loop
define('WP_USE_EXT_MYSQL', true);

if ( ! defined( 'ABSPATH' ) ) {
    define( 'ABSPATH', __DIR__ . '/' );
}

require_once ABSPATH . 'wp-settings.php';
