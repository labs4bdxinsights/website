<?php
add_filter('query_vars', function ($vars) {
    $vars[] = 'bdx_page';
    return $vars;
});
