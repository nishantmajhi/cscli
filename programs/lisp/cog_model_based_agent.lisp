;;;; Course: CSC385 Cognitive Science
;;;; Unit 5: Architecture for intelligent agents - model-based, goal-based agent
;;;; The same grid world as cog_reflex_agent.lisp, but this agent keeps an
;;;; internal model (map of squares it has seen and visited) and a goal
;;;; (visit every reachable square). It plans with breadth-first search to
;;;; the nearest unvisited square, so it cleans all the dirt and stops.
;;;; Run: sbcl --script cog_model_based_agent.lisp

(defparameter *world-template*
  '("#######"
    "#.*...#"
    "#.##*.#"
    "#*....#"
    "#######"))

(defun make-world () (map 'vector #'copy-seq *world-template*))
(defun cell (w x y) (char (aref w y) x))
(defun set-cell (w x y c) (setf (char (aref w y) x) c))
(defun dirt-left (w) (loop for row across w sum (count #\* row)))

(defparameter *moves* '((north 0 -1) (east 1 0) (south 0 1) (west -1 0)))

;; Internal model: hash of (x . y) -> :wall / :free, and set of visited squares
(defvar *model* (make-hash-table :test #'equal))
(defvar *visited* (make-hash-table :test #'equal))

(defun sense (w x y)
  "Percept: contents of own square and the four neighbours (local sensors)."
  (setf (gethash (cons x y) *model*) :free)
  (loop for (nil dx dy) in *moves*
        do (setf (gethash (cons (+ x dx) (+ y dy)) *model*)
                 (if (char= (cell w (+ x dx) (+ y dy)) #\#) :wall :free))))

(defun plan-to-unvisited (start)
  "BFS over the internal model to the nearest known-free unvisited square."
  (let ((queue (list (list start))) (seen (list start)))
    (loop while queue do
      (let* ((path (pop queue)) (pos (first path)))
        (when (and (not (gethash pos *visited*)) (eq (gethash pos *model*) :free))
          (return-from plan-to-unvisited (rest (reverse path))))
        (loop for (nil dx dy) in *moves*
              for nxt = (cons (+ (car pos) dx) (+ (cdr pos) dy))
              when (and (eq (gethash nxt *model*) :free) (not (member nxt seen :test #'equal)))
                do (push nxt seen) (setf queue (append queue (list (cons nxt path)))))))
    nil))

(let ((w (make-world)) (x 1) (y 1) (steps 0) (score 0))
  (format t "Dirt at start: ~a~%" (dirt-left w))
  (loop
    (sense w x y)
    (setf (gethash (cons x y) *visited*) t)
    (when (char= (cell w x y) #\*)
      (set-cell w x y #\.) (incf score 10)
      (format t "  step ~2d: suck at (~a,~a)~%" steps x y))
    (let ((plan (plan-to-unvisited (cons x y))))
      (when (null plan)
        (format t "Goal reached: every reachable square visited.~%") (return))
      ;; execute only the first step of the plan, then re-sense and re-plan
      (destructuring-bind (nx . ny) (first plan)
        (incf steps) (decf score 1)
        (format t "  step ~2d: move (~a,~a) -> (~a,~a)   plan length ~a~%" steps x y nx ny (length plan))
        (setf x nx y ny))))
  (format t "Dirt remaining ~a, moves ~a, score ~a~%" (dirt-left w) steps score)
  (format t "Squares in the internal model: ~a (visited ~a)~%"
          (hash-table-count *model*) (hash-table-count *visited*)))
