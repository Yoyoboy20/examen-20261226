<?php
declare(strict_types=1);

function h(mixed $value): string
{
    return htmlspecialchars((string) $value, ENT_QUOTES, 'UTF-8');
}

function ari(mixed $amount): string
{
    return number_format((float) $amount, 0, ',', ' ') . ' Ar';
}

function page(string $view, array $data = [], string $title = ''): void
{
    Flight::render($view, $data, 'content');
    Flight::render('layout', ['title' => $title]);
}
