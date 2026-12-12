;;;; Course: CSC385 Cognitive Science
;;;; Unit 6: Attention and Visuospatial attention - Treisman's feature
;;;; integration theory. In feature search (red target among green items)
;;;; the target "pops out" in parallel, so reaction time is flat in display
;;;; size. In conjunction search (red X among red Os and green Xs) attention
;;;; must visit items serially, so RT grows with display size (and target-
;;;; absent trials take about twice as long as target-present ones).
;;;; Run: sbcl --script cog_visual_attention.lisp

(defvar *seed* 31)
(defun rnd (n)
  (setf *seed* (mod (+ (* *seed* 1103515245) 12345) 2147483648))
  (mod (floor *seed* 65536) n))

(defparameter *base-rt* 400)       ; ms
(defparameter *per-item* 40)       ; ms per serially attended item

(defun make-display (n kind present)
  "Items are (colour shape). Target is (red x)."
  (let ((items (loop repeat (if present (1- n) n)
                     collect (if (eq kind :feature) '(green x)
                                 (if (zerop (rnd 2)) '(red o) '(green x))))))
    (if present (let ((pos (rnd n))) (append (subseq items 0 pos) (list '(red x)) (subseq items pos))) items)))

(defun feature-search (display)
  "Parallel: a unique colour in the red feature map is detected at once."
  (values (and (find 'red display :key #'first) t) *base-rt*))

(defun conjunction-search (display)
  "Serial self-terminating: bind features item by item with the spotlight."
  (loop for item in display for k from 1
        when (equal item '(red x)) return (values t (+ *base-rt* (* k *per-item*)))
        finally (return (values nil (+ *base-rt* (* (length display) *per-item*))))))

(defun mean-rt (kind present n trials)
  (/ (loop repeat trials
           sum (nth-value 1 (funcall (if (eq kind :feature) #'feature-search #'conjunction-search)
                                     (make-display n kind present))))
     trials 1.0))

(format t "Mean RT (ms) over 200 trials~%")
(format t "  display size   feature/present  conj/present  conj/absent~%")
(dolist (n '(4 8 16 32))
  (format t "  ~12d   ~15,0f  ~12,0f  ~11,0f~%" n
          (mean-rt :feature t n 200) (mean-rt :conjunction t n 200) (mean-rt :conjunction nil n 200)))
(format t "~%Feature search: flat slope (pop-out, pre-attentive, parallel).~%")
(format t "Conjunction search: ~~~a ms/item present, ~~~a ms/item absent (serial attention).~%"
        (/ *per-item* 2) *per-item*)
