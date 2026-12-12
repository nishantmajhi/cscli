;;;; Course: CSC385 Cognitive Science
;;;; Unit 2: Linguistics and Formal Language (Chomsky) / Unit 4: Language of
;;;; Thought - compositional syntax. A phrase-structure grammar generates
;;;; sentences (productivity: finite rules, unbounded sentences, including
;;;; recursion) and a top-down parser recovers their tree structure
;;;; (systematicity: "John loves Mary" and "Mary loves John" share structure).
;;;; Run: sbcl --script cog_formal_grammar.lisp

(defparameter *grammar*
  '((s -> (np vp))
    (np -> (det n) (det n pp) (name))
    (vp -> (v np) (v np pp) (v-intr))
    (pp -> (p np))
    (det -> the a)
    (n -> man woman dog telescope park)
    (name -> john mary)
    (v -> loves sees chases)
    (v-intr -> sleeps runs)
    (p -> with in)))

(defun rhs (cat) (cddr (assoc cat *grammar*)))

;;; Generation: all sentences up to a given length (shows productivity)
(defun generate (cat max)
  "List of word lists derivable from CAT with at most MAX words."
  (if (not (assoc cat *grammar*)) (list (list cat))
      (loop for alt in (rhs cat)
            append (if (listp alt) (expand-seq alt max) (list (list alt))))))
(defun expand-seq (cats max)
  (if (null cats) (list nil)
      (loop for first in (generate (first cats) max)
            when (<= (length first) max)
              append (loop for rest in (expand-seq (rest cats) (- max (length first)))
                           collect (append first rest)))))

;;; Parsing: top-down, returns all (tree . remaining-words)
(defun parse (cat words)
  (if (not (assoc cat *grammar*))
      (if (and words (eq (first words) cat)) (list (cons cat (rest words))) nil)
      (loop for alt in (rhs cat)
            append (if (listp alt)
                       (mapcar (lambda (r) (cons (cons cat (car r)) (cdr r))) (parse-seq alt words))
                       (if (and words (eq (first words) alt))
                           (list (cons (list cat alt) (rest words))))))))
(defun parse-seq (cats words)
  (if (null cats) (list (cons nil words))
      (loop for (tree . rest) in (parse (first cats) words)
            append (loop for (trees . rest2) in (parse-seq (rest cats) rest)
                         collect (cons (cons tree trees) rest2)))))

(defun parses (sentence)
  (mapcar #'car (remove-if-not (lambda (r) (null (cdr r))) (parse 's sentence))))

(let ((all (generate 's 5)))
  (format t "Sentences of up to 5 words: ~a; the first ten:~%" (length all))
  (loop for s in all for i below 10 do (format t "  ~(~{~a~^ ~}~)~%" s)))
(format t "Sentences of up to 8 words: ~a (recursion through PP makes the set unbounded)~%~%"
        (length (generate 's 8)))

(dolist (s '((john loves mary) (mary loves john) (the dog sleeps)
             (john sees the man with a telescope) (loves john mary)))
  (let ((ps (parses s)))
    (format t "~(~{~a~^ ~}~): ~a parse(s)~%" s (length ps))
    (dolist (p ps) (format t "    ~(~a~)~%" p))))
