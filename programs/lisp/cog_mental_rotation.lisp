;;;; Course: CSC385 Cognitive Science
;;;; Unit 3: Mental Imagery (Kosslyn's depictive view; Shepard & Metzler)
;;;; Shapes are grids of points. To decide whether a second shape is the
;;;; same object rotated or its mirror image, the model rotates its mental
;;;; image in small steps (15 degrees) until it matches - so reaction time
;;;; grows linearly with the angle, as in Shepard & Metzler's experiment.
;;;; Run: sbcl --script cog_mental_rotation.lisp

(defparameter *shape* '((0 0) (1 0) (2 0) (2 1) (2 2) (3 2)))   ; an asymmetric polyomino

(defun rotate (pts deg)
  (let* ((r (* deg (/ pi 180))) (c (cos r)) (s (sin r)))
    (mapcar (lambda (p) (list (round (- (* c (first p)) (* s (second p))))
                              (round (+ (* s (first p)) (* c (second p))))))
            pts)))
(defun mirror (pts) (mapcar (lambda (p) (list (- (first p)) (second p))) pts))

(defun normalise (pts)
  "Translate so the minimum x and y are 0, then sort - shape identity ignoring position."
  (let ((mx (reduce #'min pts :key #'first)) (my (reduce #'min pts :key #'second)))
    (sort (mapcar (lambda (p) (list (- (first p) mx) (- (second p) my))) pts)
          (lambda (a b) (or (< (first a) (first b)) (and (= (first a) (first b)) (< (second a) (second b))))))))

(defun same-p (a b) (equal (normalise a) (normalise b)))

(defparameter *base-rt* 1000)     ; ms for encoding + response
(defparameter *ms-per-step* 50)   ; ms per 15-degree rotation step

(defun judge (target probe)
  "Rotate the mental image of TARGET step by step (shorter direction) until it matches PROBE."
  (loop for steps from 0 to 12
        for angle = (* 15 steps)
        when (or (same-p (rotate target angle) probe) (same-p (rotate target (- angle)) probe))
          return (values :same angle (+ *base-rt* (* steps *ms-per-step*)))
        finally (return (values :mirror-image 180 (+ *base-rt* (* 12 *ms-per-step*) 300)))))

(defun draw (pts)
  (let ((n (normalise pts)))
    (loop for y from (reduce #'max n :key #'second) downto 0
          do (format t "      ~{~a~}~%"
                     (loop for x from 0 to (reduce #'max n :key #'first)
                           collect (if (member (list x y) n :test #'equal) "#" "."))))))

(format t "Target shape:~%") (draw *shape*)
(format t "~%Trials (probe = target rotated by an angle, or its mirror image):~%")
(dolist (trial '((0 nil) (90 nil) (180 nil) (270 nil) (90 t)))
  (destructuring-bind (angle mirrored) trial
    (let ((probe (rotate (if mirrored (mirror *shape*) *shape*) angle)))
      (multiple-value-bind (answer rot rt) (judge *shape* probe)
        (format t "  probe ~3d deg~:[~; mirrored~]: answer ~a, mental rotation ~a deg, RT ~a ms~%"
                angle mirrored answer rot rt)))))
(format t "~%RT rises linearly with angular disparity (~a ms per 15 deg): evidence that~%" *ms-per-step*)
(format t "images are transformed like pictures (depictive representation).~%")
