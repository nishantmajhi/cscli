;;;; Course: CSC385 Cognitive Science
;;;; Unit 3 / Unit 5: Cognitive models of memory - ACT-R declarative memory
;;;; Each chunk's activation follows the base-level learning equation
;;;;   B = ln( sum_j t_j^-d ),  d = 0.5  (t_j = time since the j-th use)
;;;; so practice raises activation and time lowers it (forgetting).
;;;; Retrieval probability and latency are computed from activation, which
;;;; reproduces the power law of practice and of forgetting.
;;;; Run: sbcl --script cog_declarative_memory.lisp

(defparameter *d* 0.5)       ; decay
(defparameter *tau* -3.0)    ; retrieval threshold
(defparameter *s* 0.5)       ; activation noise scale
(defparameter *f* 0.2)       ; latency factor (s)

(defun base-level (uses now)
  "USES: list of times (s) at which the chunk was created or retrieved."
  (log (reduce #'+ (mapcar (lambda (tj) (expt (- now tj) (- *d*))) uses))))

(defun p-recall (a) (/ 1.0 (+ 1.0 (exp (/ (- *tau* a) *s*)))))
(defun latency (a) (* *f* (exp (- a))))

(defun report-chunk (name uses now)
  (let ((a (base-level uses now)))
    (format t "  ~22a A = ~6,3f   P(recall) = ~5,3f   latency = ~5,3f s~%"
            name a (p-recall a) (latency a))))

(format t "1. Practice effect (tested at t = 1000 s):~%")
(loop for n in '(1 2 4 8 16)
      do (report-chunk (format nil "~a presentation(s)" n)
                 (loop for i below n collect (* i 50.0)) 1000.0))

(format t "~%2. Forgetting (one study at t = 0, tested later):~%")
(loop for delay in '(10 60 600 3600 86400)
      do (report-chunk (format nil "after ~a s" delay) '(0.0) delay))

(format t "~%3. Fan effect: a person linked to more facts is retrieved more slowly~%")
;; spreading activation S - ln(fan) from a source of weight 1
(loop for fan from 1 to 3
      do (let ((a (+ 0.0 (- 1.5 (log fan)))))
           (format t "  fan ~a: activation ~5,3f latency ~5,3f s~%" fan a (latency a))))
