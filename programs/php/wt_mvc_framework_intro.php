<?php
// Course: CSC329 Web Technology
// Unit 6: Server Side Scripting using PHP - Introduction to CodeIgniter, Laravel, WordPress
// Frameworks are built on the MVC pattern. This tiny framework in one file shows the
// parts they give you: a front controller, a router (URL -> controller method), a Model
// (data), Controllers (logic) and Views (templates with escaping), plus how the same
// code looks in Laravel, CodeIgniter 4 and WordPress (in comments).
// Run: php wt_mvc_framework_intro.php students/show/2   (or under php -S: ?r=students/show/2)

// ===================== Model: data access only =====================
class StudentModel
{
    // A real model would use PDO (see wt_db_select.php); an array keeps this demo short.
    private array $rows = [
        1 => ['id' => 1, 'name' => 'Anita Rai', 'semester' => 5],
        2 => ['id' => 2, 'name' => 'Bikash Thapa', 'semester' => 3],
        3 => ['id' => 3, 'name' => 'Chandra Gurung', 'semester' => 5],
    ];
    public function all(): array { return array_values($this->rows); }
    public function find(int $id): ?array { return $this->rows[$id] ?? null; }
    public function bySemester(int $s): array { return array_values(array_filter($this->rows, fn($r) => $r['semester'] === $s)); }
}

// ===================== View: presentation only =====================
class View
{
    // Templates are plain PHP with escaped output, like Blade ({{ $x }}) or CI views
    private const TEMPLATES = [
        'layout'        => "<!DOCTYPE html>\n<html><head><title>{title}</title></head>\n<body>\n<h1>{title}</h1>\n{content}</body></html>\n",
        'students_list' => "<ul>\n{items}</ul>\n",
        'student_item'  => "  <li><a href=\"?r=students/show/{id}\">{name}</a> (semester {semester})</li>\n",
        'student_show'  => "<p>ID: {id}</p>\n<p>Name: {name}</p>\n<p>Semester: {semester}</p>\n<p><a href=\"?r=students\">Back</a></p>\n",
        'error'         => "<p style=\"color:red\">{message}</p>\n",
    ];

    public static function render(string $name, array $data, bool $escape = true): string
    {
        $out = self::TEMPLATES[$name];
        foreach ($data as $key => $value) {
            $out = str_replace('{' . $key . '}', $escape ? htmlspecialchars((string) $value) : (string) $value, $out);
        }
        return $out;
    }

    public static function page(string $title, string $content): string
    {
        return self::render('layout', ['title' => htmlspecialchars($title), 'content' => $content], false);
    }
}

// ===================== Controllers: glue between request, model and view =====================
class StudentsController
{
    public function __construct(private StudentModel $model) {}

    // GET /students
    public function index(): string
    {
        $items = implode('', array_map(fn($s) => View::render('student_item', $s), $this->model->all()));
        return View::page('All students', View::render('students_list', ['items' => $items], false));
    }

    // GET /students/show/{id}
    public function show(string $id): string
    {
        $student = $this->model->find((int) $id);
        if (!$student) {
            http_response_code(404);
            return View::page('Not found', View::render('error', ['message' => "No student with id $id"]));
        }
        return View::page($student['name'], View::render('student_show', $student));
    }

    // GET /students/semester/{n}
    public function semester(string $n): string
    {
        $items = implode('', array_map(fn($s) => View::render('student_item', $s), $this->model->bySemester((int) $n)));
        return View::page("Semester $n", View::render('students_list', ['items' => $items], false));
    }
}

// ===================== Router + front controller =====================
// Every request enters through ONE file (index.php in a framework), which maps
// the URL to controller/method/arguments, e.g. students/show/2 -> StudentsController::show('2').
$route = trim($_GET['r'] ?? ($argv[1] ?? 'students'), '/');
$parts = explode('/', $route);
$controllerName = ucfirst(strtolower($parts[0] ?: 'students')) . 'Controller';
$method = $parts[1] ?? 'index';
$args = array_slice($parts, 2);

$controllers = ['StudentsController' => fn() => new StudentsController(new StudentModel())];
if (isset($controllers[$controllerName]) && method_exists($controllerName, $method)
    && (new ReflectionMethod($controllerName, $method))->isPublic() && $method !== '__construct') {
    echo $controllers[$controllerName]()->$method(...$args);
} else {
    http_response_code(404);
    echo View::page('404', View::render('error', ['message' => "No route for '$route'"]));
}

/* ===================== The same thing in real frameworks =====================
 * Laravel (routes/web.php + app/Http/Controllers/StudentController.php + resources/views/*.blade.php):
 *     Route::get('/students', [StudentController::class, 'index']);
 *     Route::get('/students/{id}', [StudentController::class, 'show']);
 *     public function show($id) { return view('students.show', ['student' => Student::findOrFail($id)]); }
 *     Blade view:  <p>Name: {{ $student->name }}</p>      (Eloquent ORM model: class Student extends Model {})
 *
 * CodeIgniter 4 (app/Config/Routes.php + app/Controllers/Students.php + app/Views/*.php):
 *     $routes->get('students/show/(:num)', 'Students::show/$1');
 *     public function show($id) { $m = new StudentModel(); return view('student_show', ['s' => $m->find($id)]); }
 *
 * WordPress (a CMS, not MVC): content lives in the database, themes are templates, and
 * plugins hook into events:  add_action('init', 'my_function');  add_shortcode('students', 'list_students');
 *     Template tags: <?php while (have_posts()) : the_post(); the_title(); endwhile; ?>
 */
