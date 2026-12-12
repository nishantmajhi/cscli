;;;; Course: CSC385 Cognitive Science
;;;; Unit 3: Cognitive Models of Memory - Atkinson-Shiffrin multi-store model
;;;; Items pass from a sensory register (only attended items move on) to a
;;;; short-term store of limited capacity (7 +/- 2 slots, oldest displaced);
;;;; rehearsal in STM, shared among the items held, gives each a chance per
;;;; time step to be copied into long-term memory. A free-recall test then
;;;; shows the serial position curve: primacy (from LTM) and recency (from STM).
;;;; Run: sbcl --script cog_atkinson_shiffrin_memory.lisp

(defvar *seed* 99)
(defun rnd-float ()
  (setf *seed* (mod (+ (* *seed* 1103515245) 12345) 2147483648))
  (/ (mod (floor *seed* 65536) 32768) 32768.0))

(defparameter *stm-capacity* 7)
(defparameter *rehearsal-budget* 0.5)  ; rehearsal effort per time step, shared by STM items

(defun present-list (words &key (attend-p (constantly t)) (delay 0))
  "Present WORDS one per time step. Returns (values stm ltm)."
  (let ((stm '()) (ltm '()))
    (flet ((tick ()
             ;; rehearsal: the budget is shared by the items in STM, so early items
             ;; (rehearsed while STM is still nearly empty) get more rehearsal
             (dolist (item stm)
               (when (< (rnd-float) (/ *rehearsal-budget* (length stm)))
                 (pushnew item ltm :test #'equal)))))
      (dolist (w words)
        (when (funcall attend-p w)                       ; sensory register -> attention
          (push w stm)
          (when (> (length stm) *stm-capacity*)          ; displacement
            (setf stm (subseq stm 0 *stm-capacity*))))
        (tick))
      ;; distractor task (e.g. counting backwards) empties STM without rehearsal
      (dotimes (i delay) (when stm (setf stm (butlast stm)))))
    (values stm ltm)))

(defun recall (words stm ltm)
  (mapcar (lambda (w) (if (or (member w stm :test #'equal) (member w ltm :test #'equal)) 1 0)) words))

(defparameter *list* (loop for i from 1 to 15 collect (format nil "w~2,'0d" i)))

(defun serial-position (trials delay)
  (let ((totals (make-list (length *list*) :initial-element 0)))
    (dotimes (i trials)
      (multiple-value-bind (stm ltm) (present-list *list* :delay delay)
        (setf totals (mapcar #'+ totals (recall *list* stm ltm)))))
    (mapcar (lambda (x) (/ x trials 1.0)) totals)))

(defun plot (title probs)
  (format t "~a~%" title)
  (loop for p in probs for i from 1
        do (format t "  pos ~2d ~4,2f ~a~%" i p (make-string (round (* p 40)) :initial-element #\*))))

(plot "Immediate free recall (200 simulated subjects):" (serial-position 200 0))
(format t "  -> primacy: early items were rehearsed longest and reached LTM~%")
(format t "  -> recency: the last items are still in short-term memory~%~%")
(plot "Recall after a 30-second distractor task (STM emptied):" (serial-position 200 7))
(format t "  -> the recency effect disappears; primacy remains~%")
