;;;; Course: CSC385 Cognitive Science
;;;; Unit 7: Mind Reading - metarepresentation and the false-belief task
;;;; The Sally-Anne test as a simulation. The world state is tracked
;;;; separately from each agent's beliefs; an agent only updates a belief
;;;; about an event it witnesses. A "mind-reading" model answers from
;;;; Sally's belief (passes), a model without metarepresentation answers
;;;; from the true world state (fails, like young children / the autism
;;;; hypothesis of Baron-Cohen). Also a second-order belief question.
;;;; Run: sbcl --script cog_theory_of_mind.lisp

(defvar *world* nil)                       ; alist object -> location
(defvar *beliefs* nil)                     ; alist agent -> alist object -> location
(defvar *meta* nil)                        ; (agent1 agent2 object) -> location agent1 thinks agent2 believes

(defun present-agents () (remove-if-not (lambda (a) (eq (cdr (assoc a *world*)) 'room)) '(sally anne)))

(defun event (description object location)
  (format t "  EVENT: ~a~%" description)
  (setf *world* (acons object location (remove object *world* :key #'car)))
  ;; every agent present sees the event and updates its belief...
  (dolist (a (present-agents))
    (let ((b (cdr (assoc a *beliefs*))))
      (setf *beliefs* (acons a (acons object location (remove object b :key #'car))
                             (remove a *beliefs* :key #'car)))))
  ;; ...and knows what every other present agent saw (second-order belief)
  (dolist (a1 (present-agents))
    (dolist (a2 (present-agents))
      (unless (eq a1 a2)
        (setf *meta* (acons (list a1 a2 object) location
                            (remove (list a1 a2 object) *meta* :key #'car :test #'equal)))))))

(defun move-agent (agent place)
  (format t "  EVENT: ~@(~a~) ~a~%" agent (if (eq place 'room) "comes back into the room" "goes outside"))
  (setf *world* (acons agent place (remove agent *world* :key #'car))))

(defun belief (agent object) (cdr (assoc object (cdr (assoc agent *beliefs*)))))

;; Two models of a child answering "Where will Sally look for the marble?"
(defun answer-with-tom (agent object) (belief agent object))
(defun answer-without-tom (agent object) (declare (ignore agent)) (cdr (assoc object *world*)))

(setf *world* '((sally . room) (anne . room)) *beliefs* '((sally) (anne)) *meta* nil)
(format t "Sally-Anne false-belief task:~%")
(event "Sally puts the marble in the basket" 'marble 'basket)
(move-agent 'sally 'outside)
(event "Anne moves the marble to the box" 'marble 'box)
(move-agent 'sally 'room)

(format t "~%Reality: the marble is in the ~(~a~)~%" (cdr (assoc 'marble *world*)))
(format t "Sally believes it is in the ~(~a~); Anne believes it is in the ~(~a~)~%"
        (belief 'sally 'marble) (belief 'anne 'marble))
(format t "~%Q: Where will Sally look for her marble?~%")
(format t "  Model with metarepresentation (theory of mind): the ~(~a~)  -> PASSES~%"
        (answer-with-tom 'sally 'marble))
(format t "  Model without metarepresentation:              the ~(~a~)  -> FAILS~%"
        (answer-without-tom 'sally 'marble))
(format t "~%Second-order belief: where does Anne think Sally thinks the marble is?~%")
(format t "  Anne saw Sally see it go into the ~(~a~), and Sally was absent for the move,~%"
        (cdr (assoc '(anne sally marble) *meta* :test #'equal)))
(format t "  so Anne thinks Sally thinks: the ~(~a~)~%"
        (cdr (assoc '(anne sally marble) *meta* :test #'equal)))
