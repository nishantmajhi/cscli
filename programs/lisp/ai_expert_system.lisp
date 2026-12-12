;;;; Course: CSC266 Artificial Intelligence
;;;; Unit 6.1: Expert Systems - backward chaining with WHY and HOW
;;;; A plant-disease advisor. The engine proves a hypothesis by proving the
;;;; conditions of rules that conclude it, asking the user for basic facts.
;;;; It records the proof tree to answer HOW, and the rule stack to answer WHY.
;;;; Run: sbcl --script ai_expert_system.lisp
;;;; (a scripted demo; set *interactive* to T to answer y / n / why yourself)

(defparameter *interactive* nil)

(defparameter *rules*
  '((r1 late-blight     (leaves-have-dark-patches white-mould-under-leaves wet-weather))
    (r2 early-blight    (leaves-have-dark-patches concentric-rings-on-spots))
    (r3 powdery-mildew  (white-powder-on-leaves dry-weather))
    (r4 wet-weather     (recent-heavy-rain))
    (r5 wet-weather     (high-humidity))
    (r6 dry-weather     (no-rain-for-a-week))))

(defparameter *hypotheses* '(late-blight early-blight powdery-mildew))
(defparameter *advice*
  '((late-blight . "Remove infected plants and spray a copper fungicide.")
    (early-blight . "Remove lower leaves, rotate crops, use mancozeb.")
    (powdery-mildew . "Spray sulphur or a baking-soda solution; improve air flow.")))

(defvar *known* '())          ; (fact . yes/no)
(defvar *script* '())         ; answers used in the demo

(defun askable-p (f) (not (find f *rules* :key #'second)))

(defun ask (fact stack)
  (loop
    (format t "  Is it true that ~(~a~)? " fact)
    (let ((a (if *interactive* (read) (let ((x (pop *script*))) (format t "~(~a~)~%" x) x))))
      (case a
        ((y yes) (return t))
        ((n no) (return nil))
        (why (if stack
                 (destructuring-bind (id concl conds) (first stack)
                   (format t "  WHY: I am using rule ~a: IF ~(~{~a~^ AND ~}~) THEN ~(~a~)~%"
                           id conds concl))
                 (format t "  WHY: it is a basic question~%")))))))

(defun prove (fact stack)
  "Return a proof tree for FACT or NIL."
  (let ((k (assoc fact *known*)))
    (cond (k (and (eq (cdr k) 'yes) (list fact 'known)))
          ((askable-p fact)
           (let ((ans (ask fact stack)))
             (push (cons fact (if ans 'yes 'no)) *known*)
             (and ans (list fact 'told-by-user))))
          (t (dolist (r *rules* (progn (push (cons fact 'no) *known*) nil))
               (destructuring-bind (id concl conds) r
                 (when (eq concl fact)
                   (let ((subproofs (loop for c in conds
                                          for p = (prove c (cons r stack))
                                          while p collect p into ps
                                          finally (return (and (= (length ps) (length conds)) ps)))))
                     (when subproofs
                       (push (cons fact 'yes) *known*)
                       (return (list fact 'by id subproofs)))))))))))

(defun how (proof &optional (depth 1))
  (format t "~v@T~(~a~)" (* 2 depth) (first proof))
  (case (second proof)
    (told-by-user (format t " - you told me~%"))
    (known (format t " - already established~%"))
    (by (format t " - by rule ~a from:~%" (third proof))
        (dolist (p (fourth proof)) (how p (1+ depth))))))

(defun consult (answers)
  (setf *known* '() *script* answers)
  (dolist (h *hypotheses* (format t "No diagnosis possible.~%"))
    (let ((p (prove h nil)))
      (when p
        (format t "~%Diagnosis: ~(~a~)~%Advice: ~a~%HOW:~%" h (cdr (assoc h *advice*)))
        (how p)
        (return h)))))

(format t "=== Consultation 1 ===~%")
(consult '(y y why n y))
(format t "~%=== Consultation 2 ===~%")
(consult '(n y y))
