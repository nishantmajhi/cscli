;;;; Course: CSC266 Artificial Intelligence
;;;; Unit 4.2 / 4.3: Rule Based Systems - a forward-chaining production system
;;;; Working memory is a list of facts; rules have IF patterns (with ?vars)
;;;; and THEN facts. Each cycle: match all rules (conflict set), choose one
;;;; instantiation not fired before (refraction), fire it, repeat.
;;;; Run: sbcl --script ai_production_system.lisp

(defun var-p (x) (and (symbolp x) (char= (char (symbol-name x) 0) #\?)))

(defun match (pat fact b)
  (cond ((eq b :fail) :fail)
        ((var-p pat) (let ((v (assoc pat b)))
                       (cond ((null v) (acons pat fact b))
                             ((equal (cdr v) fact) b)
                             (t :fail))))
        ((and (consp pat) (consp fact)) (match (cdr pat) (cdr fact) (match (car pat) (car fact) b)))
        ((equal pat fact) b)
        (t :fail)))

(defun match-all (patterns wm b)
  "All binding lists that satisfy every pattern against working memory."
  (if (null patterns) (list b)
      (loop for fact in wm
            for b2 = (match (first patterns) fact b)
            unless (eq b2 :fail) append (match-all (rest patterns) wm b2))))

;; (rule name (if patterns...) (then facts...))
(defparameter *rules*
  '((r1 (if (?x has hair)) (then (?x is mammal)))
    (r2 (if (?x gives milk)) (then (?x is mammal)))
    (r3 (if (?x has feathers)) (then (?x is bird)))
    (r4 (if (?x is mammal) (?x eats meat)) (then (?x is carnivore)))
    (r5 (if (?x is carnivore) (?x has tawny-colour) (?x has dark-spots)) (then (?x is cheetah)))
    (r6 (if (?x is carnivore) (?x has tawny-colour) (?x has black-stripes)) (then (?x is tiger)))
    (r7 (if (?x is bird) (?x cannot fly) (?x swims)) (then (?x is penguin)))))

(defparameter *wm*
  '((leo has hair) (leo eats meat) (leo has tawny-colour) (leo has dark-spots)
    (pingu has feathers) (pingu cannot fly) (pingu swims)))

(defun run ()
  (let ((wm (copy-list *wm*)) (fired '()) (cycle 0))
    (loop
      (let ((conflict-set
              (loop for (name (nil . ifs) (nil . thens)) in *rules*
                    append (loop for b in (match-all ifs wm nil)
                                 for new = (sublis b thens)
                                 unless (or (member (cons name new) fired :test #'equal)
                                            (every (lambda (f) (member f wm :test #'equal)) new))
                                   collect (list name new)))))
        (when (null conflict-set)
          (format t "Conflict set empty: stop.~%")
          (return wm))
        (incf cycle)
        ;; conflict resolution: first rule in rule order (rule priority)
        (destructuring-bind (name new) (first conflict-set)
          (format t "cycle ~a: conflict set ~a~%         fire ~a => add ~a~%"
                  cycle (mapcar #'first conflict-set) name new)
          (push (cons name new) fired)
          (dolist (f new) (pushnew f wm :test #'equal)))))))

(format t "Initial working memory: ~a~%~%" *wm*)
(let ((wm (run)))
  (format t "~%Conclusions:~%")
  (dolist (f (reverse wm))
    (when (member (third f) '(cheetah tiger penguin))
      (format t "  ~a~%" f))))
