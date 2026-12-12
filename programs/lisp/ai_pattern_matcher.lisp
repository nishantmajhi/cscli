;;;; Course: CSC266 Artificial Intelligence
;;;; Lab: Pattern matching in LISP (the basis of rule systems and ELIZA)
;;;; Patterns contain variables ?x (match one element) and segment
;;;; variables (?* ?x) (match any number of elements). MATCH returns the
;;;; bindings or FAIL, and the same variable must match the same thing.
;;;; Run: sbcl --script ai_pattern_matcher.lisp

(defconstant +fail+ 'fail)
(defparameter +no-bindings+ '((t . t)))

(defun variable-p (x)
  (and (symbolp x) (> (length (symbol-name x)) 1) (char= (char (symbol-name x) 0) #\?)))
(defun segment-pattern-p (p)
  (and (consp p) (consp (first p)) (eq (first (first p)) '?*)))

(defun lookup (var bindings) (cdr (assoc var bindings)))
(defun extend (var val bindings)
  (cons (cons var val) (if (equal bindings +no-bindings+) nil bindings)))

(defun match-variable (var input bindings)
  (let ((b (assoc var bindings)))
    (cond ((null b) (extend var input bindings))
          ((equal input (cdr b)) bindings)
          (t +fail+))))

(defun match (pattern input &optional (bindings +no-bindings+))
  (cond ((eq bindings +fail+) +fail+)
        ((variable-p pattern) (match-variable pattern input bindings))
        ((eql pattern input) bindings)
        ((segment-pattern-p pattern) (segment-match pattern input bindings))
        ((and (consp pattern) (consp input))
         (match (rest pattern) (rest input) (match (first pattern) (first input) bindings)))
        (t +fail+)))

;; Try every possible length for the segment, shortest first
(defun segment-match (pattern input bindings &optional (start 0))
  (let ((var (second (first pattern))) (pat (rest pattern)))
    (if (null pat)
        (match-variable var input bindings)
        (loop for pos from start to (length input)
              for b = (match pat (subseq input pos)
                             (match-variable var (subseq input 0 pos) bindings))
              unless (eq b +fail+) return b
              finally (return +fail+)))))

(defun show (pattern input)
  (let ((r (match pattern input)))
    (format t "~a~%  vs ~a~%  => ~a~%" pattern input
            (cond ((eq r +fail+) "FAIL") ((equal r +no-bindings+) "match, no bindings")
                  (t (reverse r))))))

(show '(i need a ?x) '(i need a vacation))
(show '(?x loves ?y) '(ram loves sita))
(show '(?x is ?x) '(2 is 2))
(show '(?x is ?x) '(2 is 3))
(show '((?* ?x) i want (?* ?y)) '(sometimes i want to sleep all day))
(show '(the (?* ?adj) cat sat on the ?place) '(the big black cat sat on the mat))
(show '(?x (?y ?z)) '(a (b c)))
(show '(a b c) '(a b d))

;; Using matches as simple if-then rules
(defparameter *rules*
  '(((?x is a parent of ?y) . (?y is a child of ?x))
    ((?x is taller than ?y)  . (?y is shorter than ?x))))
(defun apply-rules (fact)
  (loop for (lhs . rhs) in *rules*
        for b = (match lhs fact)
        unless (eq b +fail+) return (sublis b rhs)))
(format t "~%Rule application:~%")
(dolist (f '((ram is a parent of hari) (everest is taller than k2)))
  (format t "  ~a  =>  ~a~%" f (apply-rules f)))
