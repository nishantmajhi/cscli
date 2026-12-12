;;;; Course: CSC266 Artificial Intelligence
;;;; Unit 6.2: Natural Language Processing - an ELIZA-style chatbot
;;;; Keyword patterns with segment variables are matched against the user's
;;;; sentence; the matched pieces are reflected (I -> you, my -> your) and
;;;; substituted into a response template. Shows how shallow pattern
;;;; matching can appear to "understand" language.
;;;; Run: sbcl --script ai_eliza.lisp        (scripted conversation)
;;;;      or in the REPL: (load "ai_eliza.lisp") (eliza)   for a live chat

(defun seg-var-p (x) (and (consp x) (eq (first x) '?*)))

(defun match (pat input &optional (b '((t . t))))
  (cond ((eq b :fail) :fail)
        ((null pat) (if (null input) b :fail))
        ((seg-var-p (first pat))
         (let ((var (second (first pat))) (rest (rest pat)))
           (if (null rest) (acons var input b)
               (loop for i from 0 to (length input)
                     for r = (match rest (nthcdr i input) (acons var (subseq input 0 i) b))
                     unless (eq r :fail) return r
                     finally (return :fail)))))
        ((and input (eql (first pat) (first input))) (match (rest pat) (rest input) b))
        (t :fail)))

(defparameter *reflections*
  '((i . you) (me . you) (my . your) (am . are) (you . i) (your . my) (mine . yours) (myself . yourself)))
(defun reflect (words) (mapcar (lambda (w) (or (cdr (assoc w *reflections*)) w)) words))

(defparameter *rules*
  '((((?* x) hello (?* y))        (hello. how are you feeling today?))
    (((?* x) i need (?* y))       (why do you need ?y ?) (would ?y really help you?))
    (((?* x) i am (?* y))         (how long have you been ?y ?) (why do you think you are ?y ?))
    (((?* x) i feel (?* y))       (do you often feel ?y ?) (what makes you feel ?y ?))
    (((?* x) my mother (?* y))    (tell me more about your family.))
    (((?* x) my (?* y))           (your ?y ?) (why do you say your ?y ?))
    (((?* x) because (?* y))      (is that the real reason?))
    (((?* x) exam (?* y))         (exams can be stressful. how do you prepare?))
    (((?* x) yes (?* y))          (you seem quite sure.))
    (((?* x) no (?* y))           (why not?))
    (((?* x) computer (?* y))     (do computers worry you?))
    (((?* x))                     (please go on.) (tell me more.) (i see.))))

(defvar *turn* 0)
(defun respond (input)
  (dolist (r *rules*)
    (let ((b (match (first r) input)))
      (unless (eq b :fail)
        (let* ((responses (rest r))
               (template (nth (mod *turn* (length responses)) responses)))
          (incf *turn*)
          (return
            (loop for w in template
                  append (cond ((eq w '?y) (reflect (cdr (assoc 'y b))))
                               (t (list w))))))))))

(defun words (string)
  (let ((clean (substitute-if #\Space (lambda (c) (find c ".,!?")) (string-downcase string))))
    (with-input-from-string (s clean)
      (loop for w = (read s nil) while w collect w))))

(defun eliza ()
  (format t "ELIZA: Hello, I am Eliza. Type bye to stop.~%")
  (loop (format t "YOU: ") (finish-output)
        (let ((in (words (read-line))))
          (when (member 'bye in) (return (format t "ELIZA: Goodbye.~%")))
          (format t "ELIZA: ~(~{~a~^ ~}~)~%" (respond in)))))

;; Scripted demo
(dolist (line '("Hello there"
                "I am worried about my exams"
                "I need a long holiday"
                "I feel tired all the time"
                "My mother says I work too hard"
                "Because I study all night"
                "My computer keeps crashing"
                "Yes"))
  (format t "YOU:   ~a~%ELIZA: ~(~{~a~^ ~}~)~%" line (respond (words line))))
