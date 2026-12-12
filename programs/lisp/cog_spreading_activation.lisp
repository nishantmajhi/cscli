;;;; Course: CSC385 Cognitive Science
;;;; Unit 3: Cognitive models of memory - semantic network with spreading
;;;; activation (Collins & Loftus). Activating a concept sends a decaying
;;;; share of its activation along weighted links each time step; related
;;;; concepts become primed, which models semantic priming and
;;;; associative recall.
;;;; Run: sbcl --script cog_spreading_activation.lisp

;; (from to weight) - links are symmetric
(defparameter *links*
  '((doctor nurse 0.9) (doctor hospital 0.8) (nurse hospital 0.7) (doctor medicine 0.6)
    (bread butter 0.9) (bread bakery 0.7) (butter milk 0.5) (milk cow 0.6)
    (hospital ambulance 0.6) (fire ambulance 0.5) (fire red 0.6) (red apple 0.5)
    (apple fruit 0.8) (fruit bread 0.2)))

(defparameter *nodes*
  (remove-duplicates (loop for (a b) in *links* collect a collect b)))

(defun neighbours (n)
  (loop for (a b w) in *links*
        when (eq a n) collect (cons b w)
        when (eq b n) collect (cons a w)))

(defun spread (sources &key (steps 3) (decay 0.4) (retention 0.5) (threshold 0.01))
  "SOURCES: alist node -> initial activation. Each step a node keeps RETENTION
of its activation and receives DECAY x weight x activation from each neighbour.
Returns the final activations, highest first."
  (let ((act (make-hash-table)))
    (dolist (s sources) (setf (gethash (car s) act) (cdr s)))
    (dotimes (step steps)
      (let ((new (make-hash-table)))
        (maphash (lambda (k v) (setf (gethash k new) (* retention v))) act)
        (maphash (lambda (node a)
                   (when (> a threshold)
                     (dolist (nb (neighbours node))
                       (incf (gethash (car nb) new 0) (* a (cdr nb) decay)))))
                 act)
        ;; activation is capped at 1.0
        (maphash (lambda (k v) (setf (gethash k new) (min 1.0 v))) new)
        (setf act new)))
    (sort (loop for n in *nodes* collect (cons n (gethash n act 0))) #'> :key #'cdr)))

(defun show (title sources)
  (format t "~%~a~%" title)
  (loop for (n . a) in (spread sources)
        for i from 0 below 8
        when (> a 0) do (format t "  ~10a ~5,3f ~a~%" n a (make-string (round (* a 30)) :initial-element #\#))))

(show "Activate DOCTOR:" '((doctor . 1.0)))
(show "Activate BREAD:" '((bread . 1.0)))
(show "Activate FIRE and HOSPITAL together (both prime AMBULANCE):" '((fire . 1.0) (hospital . 1.0)))

;; Lexical decision priming: reaction time falls with prior activation
(format t "~%Semantic priming in a lexical decision task (prime = DOCTOR):~%")
(let ((act (spread '((doctor . 1.0)))))
  (dolist (target '(nurse hospital bread cow))
    (let* ((a (cdr (assoc target act)))
           (rt (- 600 (* 150 a))))
      (format t "  target ~8a activation ~5,3f -> predicted RT ~d ms~%" target a (round rt)))))
