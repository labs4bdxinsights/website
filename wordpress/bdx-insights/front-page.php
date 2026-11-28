<?php
defined('ABSPATH') || exit;

$pages = [
    '' => 'index.html',
    'claude' => 'claude.html',
    'partner-brief' => 'partner-brief.html',
];
$page = (string) get_query_var('bdx_page', '');

if (!isset($pages[$page])) {
    status_header(404);
    exit;
}

$html = file_get_contents(__DIR__ . '/dist/' . $pages[$page]);
$home = home_url('/');
$assets = get_theme_file_uri('dist/assets/');
$html = strtr($html, [
    './assets/' => esc_url($assets),
    './index.html' => esc_url($home),
    './claude.html' => esc_url(add_query_arg('bdx_page', 'claude', $home)),
    './partner-brief.html' => esc_url(add_query_arg('bdx_page', 'partner-brief', $home)),
]);

ob_start();
wp_head();
$head = ob_get_clean();
ob_start();
wp_footer();
$footer = ob_get_clean();

echo strtr($html, ['</head>' => $head . '</head>', '</body>' => $footer . '</body>']);
