;;;; Course: CSC385 Cognitive Science
;;;; Unit 4: Physical Symbol System Hypothesis - problem solving by symbol
;;;; structures (Newell & Simon's General Problem Solver).
;;;; States are sets of symbolic conditions; operators have preconditions,
;;;; an add list and a delete list. Means-ends analysis finds a difference
;;;; between the current state and the goal, picks an operator that removes
;;;; it, and recursively achieves that operator's preconditions as sub-goals.
;;;; Run: sbcl --script cog_means_ends_analysis.lisp

(defstruct op action preconds add-list del-list)

(defparameter *school-ops*
  (list
   (make-op :action 'drive-son-to-school :preconds '(son-at-home car-works)
            :add-list '(son-at-school) :del-list '(son-at-home))
   (make-op :action 'shop-installs-battery :preconds '(car-needs-battery shop-knows-problem shop-has-money)
            :add-list '(car-works))
   (make-op :action 'tell-shop-problem :preconds '(in-communication-with-shop)
            :add-list '(shop-knows-problem))
   (make-op :action 'telephone-shop :preconds '(know-phone-number)
            :add-list '(in-communication-with-shop))
   (make-op :action 'look-up-number :preconds '(have-phone-book)
            :add-list '(know-phone-number))
   (make-op :action 'give-shop-money :preconds '(have-money)
            :add-list '(shop-has-money) :del-list '(have-money))))

(defvar *ops* nil)
(defvar *depth* 0)

(defun achieve (state goal stack)
  "Return the new state with GOAL true, or NIL. STACK prevents goal loops."
  (format t "~v@TGoal: ~(~a~)~%" (* 2 *depth*) goal)
  (cond ((member goal state) state)
        ((member goal stack) nil)
        (t (some (lambda (op) (apply-op state goal op stack))
                 (remove-if-not (lambda (op) (member goal (op-add-list op))) *ops*)))))

(defun achieve-all (state goals stack)
  (let ((current state))
    (and (every (lambda (g) (setf current (achieve current g stack))) goals)
         ;; protect against a later sub-goal undoing an earlier one
         (every (lambda (g) (member g current)) goals)
         current)))

(defun apply-op (state goal op stack)
  (format t "~v@TConsider: ~(~a~)~%" (* 2 *depth*) (op-action op))
  (let ((new (let ((*depth* (1+ *depth*)))
               (achieve-all state (op-preconds op) (cons goal stack)))))
    (when new
      (format t "~v@TAction: ~(~a~)~%" (* 2 *depth*) (op-action op))
      (append (remove-if (lambda (x) (member x (op-del-list op))) new)
              (cons (list 'executing (op-action op)) (op-add-list op))))))

(defun gps (state goals ops)
  (let ((*ops* ops))
    (let ((final (achieve-all (cons '(start) state) goals nil)))
      (if final
          (remove-if-not (lambda (x) (and (consp x) (member (first x) '(start executing)))) final)
          'failed))))

(format t "Problem: get the son to school; the car needs a battery.~%~%")
(let ((plan (gps '(son-at-home car-needs-battery have-money have-phone-book)
                 '(son-at-school) *school-ops*)))
  (format t "~%Plan:~%~{  ~(~a~)~%~}" plan))
(format t "~%Same problem without a phone book:~%")
(let ((plan (gps '(son-at-home car-needs-battery have-money) '(son-at-school) *school-ops*)))
  (format t "~%Result: ~a~%" plan))
