<?php
// Prueba rápida del stack: PHP + MariaDB + PostgreSQL.
header('Content-Type: text/plain; charset=utf-8');
echo "BlyadLinux stack test\n";
echo "PHP " . PHP_VERSION . "\n";
try {
    $m = new PDO('mysql:host=127.0.0.1;dbname=blyad;charset=utf8mb4', 'blyad', 'blyad');
    echo "MariaDB: " . $m->query('SELECT VERSION()')->fetchColumn() . "\n";
} catch (Throwable $e) {
    echo "MariaDB ERROR: " . $e->getMessage() . "\n";
}
try {
    $p = new PDO('pgsql:host=127.0.0.1;dbname=blyad', 'blyad', 'blyad');
    echo "PostgreSQL: " . $p->query('SELECT VERSION()')->fetchColumn() . "\n";
} catch (Throwable $e) {
    echo "PostgreSQL ERROR: " . $e->getMessage() . "\n";
}
