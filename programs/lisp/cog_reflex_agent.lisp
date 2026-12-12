;;;; Course: CSC385 Cognitive Science
;;;; Unit 5: Architecture for intelligent agents - a simple reflex agent
;;;; A robot in a grid world perceives only its own square and whether the
;;;; square ahead is a wall. Condition-action rules map the current percept
;;;; straight to an action (no memory). It cleans dirt it stands on, but can
;;;; loop forever because it cannot remember where it has been.
;;;; Run: sbcl --script cog_reflex_agent.lisp

(defparameter *world-template*
  '("#######"
    "#.*...#"
    "#.##*.#"
    "#*....#"
    "#######"))   ; # wall, * dirt, . clean floor

(defun make-world () (map 'vector #'copy-seq *world-template*))
(defun cell (w x y) (char (aref w y) x))
(defun set-cell (w x y c) (setf (char (aref w y) x) c))

(defparameter *dirs* '((north 0 -1) (east 1 0) (south 0 1) (west -1 0)))
(defun turn-right (d) (let ((i (position d *dirs* :key #'first))) (first (nth (mod (1+ i) 4) *dirs*))))
(defun ahead (x y d) (let ((v (cdr (assoc d *dirs*)))) (values (+ x (first v)) (+ y (second v)))))

;; Percept: (dirty-p wall-ahead-p)
(defun percept (w x y d)
  (multiple-value-bind (ax ay) (ahead x y d)
    (list (char= (cell w x y) #\*) (char= (cell w ax ay) #\#))))

;; Condition-action rules
(defun reflex-agent (p)
  (destructuring-bind (dirty wall) p
    (cond (dirty 'suck)
          (wall 'turn-right)
          (t 'forward))))

(defun show (w x y)
  (loop for row across w for j from 0 do
    (format t "    ~a~%" (if (= j y) (let ((r (copy-seq row))) (setf (char r x) #\R) r) row))))

(defun dirt-left (w) (loop for row across w sum (count #\* row)))

(let ((w (make-world)) (x 1) (y 1) (d 'east) (score 0))
  (format t "Initial world (R = robot), dirt = ~a~%" (dirt-left w))
  (show w x y)
  (loop for step from 1 to 30 do
    (let* ((p (percept w x y d)) (a (reflex-agent p)))
      (case a
        (suck (set-cell w x y #\.) (incf score 10))
        (turn-right (setf d (turn-right d)))
        (forward (multiple-value-setq (x y) (ahead x y d)) (decf score 1)))
      (format t "  step ~2d percept ~a -> ~a~%" step p a)
      (when (zerop (dirt-left w))
        (format t "All dirt cleaned at step ~a.~%" step) (return))))
  (show w x y)
  (format t "Dirt remaining ~a, score ~a~%" (dirt-left w) score)
  (format t "Note: with no memory the agent circles the outer corridor;~%")
  (format t "dirt it never steps on stays (see cog_model_based_agent.lisp).~%"))
