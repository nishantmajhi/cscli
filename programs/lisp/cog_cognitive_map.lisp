;;;; Course: CSC385 Cognitive Science
;;;; Unit 3: Cognitive Maps (Tolman) - route knowledge vs survey knowledge
;;;; A rat that has only learned one route by stimulus-response (a chain of
;;;; turns) is lost when that route is blocked. A rat with a cognitive map
;;;; (an internal graph of places with distances) plans a detour or a
;;;; shortcut with Dijkstra's algorithm - the classic sunburst-maze idea.
;;;; Run: sbcl --script cog_cognitive_map.lisp

;; Places in the maze and corridor lengths
(defparameter *maze*
  '((start a 2) (a b 2) (b food 2) (start c 3) (c food 4) (a d 3) (d food 2) (start e 6) (e food 1)))

(defun neighbours (p blocked)
  (loop for (x y d) in *maze*
        unless (member (list x y) blocked :test (lambda (e b) (or (equal e b) (equal (reverse e) b))))
          when (eq x p) collect (cons y d)
          when (eq y p) collect (cons x d)))

(defun dijkstra (from to &optional blocked)
  (let ((dist (list (cons from 0))) (prev '()) (done '()))
    (loop
      (let ((cur (first (sort (remove-if (lambda (e) (member (car e) done)) dist) #'< :key #'cdr))))
        (when (null cur) (return nil))
        (when (eq (car cur) to)
          (return (values (reverse (loop for p = to then (cdr (assoc p prev)) while p collect p))
                          (cdr cur))))
        (push (car cur) done)
        (loop for (n . d) in (neighbours (car cur) blocked)
              for nd = (+ (cdr cur) d)
              for old = (assoc n dist)
              when (or (null old) (< nd (cdr old)))
                do (if old (setf (cdr old) nd) (push (cons n nd) dist))
                   (setf prev (cons (cons n (car cur)) (remove n prev :key #'car))))))))

;; Stimulus-response learner: a memorised chain of places
(defparameter *learned-route* '(start a b food))
(defun follow-route (route blocked)
  (loop for (x y) on route while y
        do (when (member (list x y) blocked :test #'equal)
             (return-from follow-route (format nil "blocked between ~(~a and ~a~): no alternative known" x y))))
  (format nil "reached food via ~(~a~)" route))

(format t "Training: both rats learn the path START -> A -> B -> FOOD.~%~%")
(format t "Test 1, nothing blocked:~%")
(format t "  S-R rat:  ~a~%" (follow-route *learned-route* nil))
(multiple-value-bind (p d) (dijkstra 'start 'food)
  (format t "  Map rat:  shortest path ~(~a~), length ~a~%" p d))
(format t "~%Test 2, corridor A-B blocked:~%")
(format t "  S-R rat:  ~a~%" (follow-route *learned-route* '((a b))))
(multiple-value-bind (p d) (dijkstra 'start 'food '((a b)))
  (format t "  Map rat:  detour ~(~a~), length ~a~%" p d))
(format t "~%Test 3, corridors A-B and START-C blocked:~%")
(multiple-value-bind (p d) (dijkstra 'start 'food '((a b) (start c)))
  (format t "  Map rat:  detour ~(~a~), length ~a~%" p d))
