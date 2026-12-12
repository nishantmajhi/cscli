;;;; Course: CSC266 Artificial Intelligence
;;;; Unit 3.3: Uninformed Search - BFS, DFS, Depth-Limited and Iterative
;;;; Deepening Search on the same graph, printing the order in which nodes
;;;; are expanded and the path found.
;;;; Run: sbcl --script ai_uninformed_search.lisp

(defparameter *graph*
  '((s a b) (a s c d) (b s e f) (c a h) (d a g) (e b h) (f b g) (g d f) (h c e)))

(defun neighbours (n) (cdr (assoc n *graph*)))

;; A frontier entry is a path, most recent node first.
(defun generic-search (start goal combine)
  "COMBINE decides where new paths go: at the back (BFS) or front (DFS)."
  (let ((frontier (list (list start))) (expanded '()) (seen (list start)))
    (loop while frontier do
      (let* ((path (pop frontier)) (node (first path)))
        (push node expanded)
        (when (eq node goal)
          (return-from generic-search (values (reverse path) (reverse expanded))))
        (let ((new (loop for m in (neighbours node)
                         unless (member m seen)
                           collect (progn (push m seen) (cons m path)))))
          (setf frontier (funcall combine new frontier)))))
    (values nil (reverse expanded))))

(defun bfs (s g) (generic-search s g (lambda (new old) (append old new))))
(defun dfs (s g) (generic-search s g (lambda (new old) (append new old))))

;; Depth-limited search, recursive; returns path or :cutoff / nil
(defun dls (node goal limit &optional (path (list node)))
  (cond ((eq node goal) (reverse path))
        ((= limit 0) :cutoff)
        (t (let ((cutoff nil))
             (dolist (m (neighbours node) (if cutoff :cutoff nil))
               (unless (member m path)
                 (let ((r (dls m goal (1- limit) (cons m path))))
                   (cond ((eq r :cutoff) (setf cutoff t))
                         (r (return r))))))))))

(defun ids (start goal &optional (max 10))
  (loop for limit from 0 to max
        for r = (dls start goal limit)
        do (format t "  limit ~a: ~a~%" limit (if (eq r :cutoff) "cut off" r))
        when (and r (not (eq r :cutoff))) return r))

(format t "Graph: ~a~%Start S, goal G~%~%" *graph*)
(multiple-value-bind (p e) (bfs 's 'g)
  (format t "BFS expanded ~a~%    path ~a (shortest in steps)~%" e p))
(multiple-value-bind (p e) (dfs 's 'g)
  (format t "DFS expanded ~a~%    path ~a~%" e p))
(format t "Depth-limited search, limit 2: ~a~%" (dls 's 'g 2))
(format t "Depth-limited search, limit 3: ~a~%" (dls 's 'g 3))
(format t "Iterative deepening:~%")
(ids 's 'g)
