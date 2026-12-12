;;;; Course: CSC266 Artificial Intelligence
;;;; Unit 3.6: Constraint Satisfaction Problems - backtracking search with
;;;; forward checking and the MRV (minimum remaining values) heuristic.
;;;; Solves map colouring of Australia and the 8-queens problem with the
;;;; same general CSP solver, counting the assignments tried.
;;;; Run: sbcl --script ai_csp_backtracking.lisp

(defvar *tries* 0)

;; A CSP: variables, domains (alist var -> values), and a CONSISTENT-P
;; function telling whether two assignments (x . vx) (y . vy) agree.
(defun solve (vars domains consistent-p &optional (assignment '()))
  (if (= (length assignment) (length vars))
      assignment
      ;; MRV: choose the unassigned variable with the fewest values left
      (let* ((unassigned (remove-if (lambda (v) (assoc v assignment)) vars))
             (var (first (sort (copy-list unassigned) #'<
                               :key (lambda (v) (length (cdr (assoc v domains))))))))
        (dolist (val (cdr (assoc var domains)) nil)
          (incf *tries*)
          ;; forward checking: prune neighbours' domains
          (let ((pruned (loop for (v . vals) in domains
                              collect (cons v (if (or (eq v var) (assoc v assignment)) vals
                                                  (remove-if-not (lambda (x) (funcall consistent-p var val v x))
                                                                 vals))))))
            (unless (some (lambda (d) (null (cdr d))) pruned)      ; a domain wiped out
              (let ((r (solve vars (cons (cons var (list val)) (remove var pruned :key #'car))
                              consistent-p (acons var val assignment))))
                (when r (return r)))))))))

;;; Map colouring
(defparameter *neighbours*
  '((wa nt sa) (nt wa sa q) (sa wa nt q nsw v) (q nt sa nsw) (nsw q sa v) (v sa nsw) (t)))
(defun map-ok (x vx y vy) (or (not (member y (cdr (assoc x *neighbours*)))) (not (eq vx vy))))
(setf *tries* 0)
(let* ((vars (mapcar #'first *neighbours*))
       (sol (solve vars (mapcar (lambda (v) (list v 'red 'green 'blue)) vars) #'map-ok)))
  (format t "Map colouring of Australia (~a assignments tried):~%" *tries*)
  (dolist (v vars) (format t "  ~4a ~a~%" v (cdr (assoc v sol)))))

;;; 8-queens: variable = column, value = row
(defun queens-ok (c1 r1 c2 r2) (and (/= r1 r2) (/= (abs (- r1 r2)) (abs (- c1 c2)))))
(setf *tries* 0)
(let* ((vars (loop for c below 8 collect c))
       (sol (solve vars (mapcar (lambda (c) (cons c (loop for r below 8 collect r))) vars) #'queens-ok)))
  (format t "~%8-queens (~a assignments tried):~%" *tries*)
  (dotimes (r 8)
    (format t "  ~{~a~^ ~}~%" (loop for c below 8 collect (if (= (cdr (assoc c sol)) r) "Q" "."))))
  (format t "  rows by column: ~a~%" (loop for c below 8 collect (cdr (assoc c sol)))))
