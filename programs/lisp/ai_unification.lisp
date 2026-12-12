;;;; Course: CSC266 Artificial Intelligence
;;;; Unit 4.4: Inference with FOPL - Unification (with occurs check)
;;;; Terms are lists like (knows john ?x); symbols starting with ? are
;;;; variables. UNIFY returns the most general unifier as an alist, or FAIL.
;;;; Run: sbcl --script ai_unification.lisp

(defun var-p (x) (and (symbolp x) (char= (char (symbol-name x) 0) #\?)))

(defun binding (v s) (assoc v s))

(defun subst-term (s term)
  "Apply substitution S to TERM, following chains of bindings."
  (cond ((var-p term) (let ((b (binding term s))) (if b (subst-term s (cdr b)) term)))
        ((consp term) (cons (subst-term s (car term)) (subst-term s (cdr term))))
        (t term)))

(defun occurs-p (v term s)
  (let ((term (subst-term s term)))
    (cond ((eq v term) t)
          ((consp term) (or (occurs-p v (car term) s) (occurs-p v (cdr term) s)))
          (t nil))))

(defun unify (x y &optional (s '()))
  (cond ((eq s 'fail) 'fail)
        ((equal x y) s)
        ((var-p x) (unify-var x y s))
        ((var-p y) (unify-var y x s))
        ((and (consp x) (consp y))
         (unify (cdr x) (cdr y) (unify (car x) (car y) s)))
        (t 'fail)))

(defun unify-var (v x s)
  (cond ((binding v s) (unify (cdr (binding v s)) x s))
        ((and (var-p x) (binding x s)) (unify v (cdr (binding x s)) s))
        ((occurs-p v x s) 'fail)                 ; ?x = f(?x) has no finite solution
        (t (acons v x s))))

(defun show (a b)
  (let ((s (unify a b)))
    (format t "UNIFY ~a~%  and ~a~%" a b)
    (if (eq s 'fail)
        (format t "  => FAIL~%")
        (format t "  => MGU ~a~%     result ~a~%"
                (mapcar (lambda (p) (list (car p) '/ (subst-term s (cdr p)))) (reverse s))
                (subst-term s a)))))

(show '(knows john ?x) '(knows john jane))
(show '(knows john ?x) '(knows ?y bill))
(show '(knows john ?x) '(knows ?y (mother ?y)))
(show '(knows john ?x) '(knows ?x elizabeth))
(show '(p ?x (f ?y) ?z) '(p a (f b) (g ?x)))
(show '(p ?x ?x) '(p (f ?y) (f a)))
(show '?x '(f ?x))
(show '(f a b) '(g a b))
