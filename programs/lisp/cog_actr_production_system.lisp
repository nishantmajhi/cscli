;;;; Course: CSC385 Cognitive Science
;;;; Unit 5: Cognitive System - the ACT-R architecture (a toy version)
;;;; Buffers (goal, retrieval) hold chunks; declarative memory holds facts;
;;;; production rules fire one at a time when their conditions match the
;;;; buffers, each costing 50 ms of simulated time. The classic "count
;;;; from 2 to 5" and "add by counting" models are traced step by step.
;;;; Run: sbcl --script cog_actr_production_system.lisp

;; Declarative memory: count-order facts (first second)
(defparameter *dm* '((count-order 1 2) (count-order 2 3) (count-order 3 4)
                     (count-order 4 5) (count-order 5 6) (count-order 6 7)))

(defvar *goal* nil)        ; plist of slots
(defvar *retrieval* nil)   ; last retrieved chunk or :failure
(defvar *time* 0.0)

(defun goal-slot (s) (getf *goal* s))
(defun set-slot (s v) (setf (getf *goal* s) v))

(defun retrieve (pattern)
  "Request a chunk matching PATTERN (NIL = wildcard); takes 50 ms."
  (incf *time* 0.05)
  (setf *retrieval*
        (or (find-if (lambda (c) (every (lambda (p x) (or (null p) (eql p x))) pattern c)) *dm*)
            :failure)))

;; Productions: (name condition action) - condition/action are functions
(defparameter *count-productions*
  (list
   (list 'start
         (lambda () (and (eq (goal-slot :state) 'start)))
         (lambda () (set-slot :state 'counting) (retrieve (list 'count-order (goal-slot :current) nil))))
   (list 'increment
         (lambda () (and (eq (goal-slot :state) 'counting) (consp *retrieval*)
                         (not (eql (goal-slot :current) (goal-slot :end)))))
         (lambda () (let ((next (third *retrieval*)))
                      (format t "        say ~a~%" next)
                      (set-slot :current next)
                      (retrieve (list 'count-order next nil)))))
   (list 'stop
         (lambda () (and (eq (goal-slot :state) 'counting) (eql (goal-slot :current) (goal-slot :end))))
         (lambda () (set-slot :state 'done)))))

(defparameter *add-productions*
  ;; add ARG1 + ARG2 by counting up ARG2 times: keep a running sum and a counter
  (list
   (list 'initialise-addition
         (lambda () (eq (goal-slot :state) 'start))
         (lambda () (set-slot :sum (goal-slot :arg1)) (set-slot :count 0) (set-slot :state 'step)
                    (retrieve (list 'count-order (goal-slot :arg1) nil))))
   (list 'increment-sum
         (lambda () (and (eq (goal-slot :state) 'step) (consp *retrieval*) (eql (second *retrieval*) (goal-slot :sum))
                         (not (eql (goal-slot :count) (goal-slot :arg2)))))
         (lambda () (set-slot :sum (third *retrieval*)) (set-slot :state 'count-step)
                    (retrieve (list 'count-order (goal-slot :count) nil))))
   (list 'increment-count
         (lambda () (and (eq (goal-slot :state) 'count-step) (consp *retrieval*)))
         (lambda () (set-slot :count (third *retrieval*)) (set-slot :state 'step)
                    (retrieve (list 'count-order (goal-slot :sum) nil))))
   (list 'start-count-from-zero              ; count-order 0 1 is not in DM: treat 0 specially
         (lambda () (and (eq (goal-slot :state) 'count-step) (eq *retrieval* :failure) (eql (goal-slot :count) 0)))
         (lambda () (set-slot :count 1) (set-slot :state 'step)
                    (retrieve (list 'count-order (goal-slot :sum) nil))))
   (list 'terminate-addition
         (lambda () (and (eq (goal-slot :state) 'step) (eql (goal-slot :count) (goal-slot :arg2))))
         (lambda () (set-slot :state 'done)))))

(defun run-model (productions goal)
  (setf *goal* (copy-list goal) *retrieval* nil *time* 0.0)
  (format t "goal: ~a~%" *goal*)
  (loop
    (let ((matching (remove-if-not (lambda (p) (funcall (second p))) productions)))
      (when (or (null matching) (eq (goal-slot :state) 'done))
        (format t "  ~,3fs  no production / goal done: ~a~%" *time* *goal*)
        (return))
      ;; conflict resolution: first matching production (all utilities equal)
      (let ((p (first matching)))
        (incf *time* 0.05)                          ; production firing time
        (format t "  ~,3fs  fire ~a~%" *time* (first p))
        (funcall (third p))))))

(format t "Model 1: count from 2 to 5~%")
(run-model *count-productions* '(:state start :current 2 :end 5))
(format t "~%Model 2: add 3 + 2 by counting~%")
(run-model *add-productions* '(:state start :arg1 3 :arg2 2))
(format t "Answer in the goal buffer: ~a~%" (goal-slot :sum))
