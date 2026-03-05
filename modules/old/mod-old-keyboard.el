;;; mod-old-keyboard.el --- keyboard configuration       -*- lexical-binding: t; -*-

;; Copyright (C) 2026  lispcat

;; Author: lispcat <187922791+lispcat@users.noreply.github.com>
;; Keywords: local

;; This program is free software; you can redistribute it and/or modify
;; it under the terms of the GNU General Public License as published by
;; the Free Software Foundation, either version 3 of the License, or
;; (at your option) any later version.

;; This program is distributed in the hope that it will be useful,
;; but WITHOUT ANY WARRANTY; without even the implied warranty of
;; MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
;; GNU General Public License for more details.

;; You should have received a copy of the GNU General Public License
;; along with this program.  If not, see <https://www.gnu.org/licenses/>.

;;; Commentary:

;; This module configures keyboard-related features.

;;; Code:

;;;; Quality of Life:

(setup emacs
  ;; Actuates Meta key by default
  (global-set-key (kbd "<escape>") 'keyboard-escape-quit)

  ;; Shorten yes/no prompts to y/n
  (defalias 'yes-or-no-p 'y-or-n-p)

  ;; By default, Emacs thinks two spaces after a period is a sentence.
  ;; This changes that to just one space.
  (setq sentence-end-double-space nil)

  ;; nice keybinds for navigation
  (global-set-key (kbd "M-p") (kbd "M-- 1 C-v"))
  (global-set-key (kbd "M-n") (kbd "M-- 1 M-v"))

  (defun ri/scroll-down-half-page ()
    (interactive)
    (scroll-up-command (/ (window-body-height) 2)))

  (defun ri/scroll-up-half-page ()
    (interactive)
    (scroll-down-command (/ (window-body-height) 2))))

;;;; Meow

(defun ri/meow-setup ()
  (setq meow-cheatsheet-layout meow-cheatsheet-layout-dvp)
  (meow-motion-overwrite-define-key
   ;; custom keybinding for motion state
   '("<escape>" . ignore)
   '("t" . "p") ;; improved solution? (access Motion "t" with "SPC t")
   )
  (meow-leader-define-key
   '("u" . meow-universal-argument)
   '("t" . "H-t")
   ;; '("p" . "H-p")
   ;; '("u" . ctl-x-map)
   '("1" . meow-digit-argument)
   '("2" . meow-digit-argument)
   '("3" . meow-digit-argument)
   '("4" . meow-digit-argument)
   '("5" . meow-digit-argument)
   '("6" . meow-digit-argument)
   '("7" . meow-digit-argument)
   '("8" . meow-digit-argument)
   '("9" . meow-digit-argument)
   '("0" . meow-digit-argument)
   '("/" . meow-keypad-describe-key)
   '("?" . meow-cheatsheet))
  (meow-normal-define-key
   ;; make S-<num> easier to hit with DVP by using symbols.
   '("*" . meow-expand-0)
   '("=" . meow-expand-9)
   '("!" . meow-expand-8)
   '("[" . meow-expand-7)
   '("]" . meow-expand-6)
   '("{" . meow-expand-5)
   '("+" . meow-expand-4)
   '("}" . meow-expand-3)
   '(")" . meow-expand-2)
   '("(" . meow-expand-1)
   '("1" . digit-argument)
   '("2" . digit-argument)
   '("3" . digit-argument)
   '("4" . digit-argument)
   '("5" . digit-argument)
   '("6" . digit-argument)
   '("7" . digit-argument)
   '("8" . digit-argument)
   '("9" . digit-argument)
   '("0" . digit-argument)
   ;; symbols
   '("-" . negative-argument)
   '(";" . meow-reverse)
   '(":" . consult-goto-line) ;; moved from "Q" and "E"
   '("," . meow-inner-of-thing)
   '("." . meow-bounds-of-thing)
   '("<" . meow-beginning-of-thing)
   '(">" . meow-end-of-thing)
   ;; basic letters
   '("a" . meow-append)
   '("A" . meow-open-below)
   '("b" . meow-back-word)
   '("B" . meow-back-symbol)
   '("c" . meow-change)
   ;; '("d" . ri/meow-delete-or-kill)
   '("d" . meow-delete) ; i want "d" to delete char after meow-prev/next-word, so dont use former
   '("D" . meow-backward-delete)
   '("e" . meow-line)
   ;; '("E" . meow-goto-line) ;; removed, since ":" for it works
   '("f" . meow-find)
   '("F" . meow-search) ;; moved from "s" ("s" is used for movement)
   '("g" . meow-cancel-selection)
   '("G" . meow-grab)
   ;; H Directional key moved to the bottom
   '("i" . meow-insert)
   '("I" . meow-open-above)
   '("j" . meow-join)
   '("k" . meow-kill)
   '("l" . meow-till)
   ;; '("m" . meow-mark-word) ;; swap with w, next-word (because "b"/"m" is easy for mvmnt)
   ;; '("M" . meow-mark-symbol) ;; swap with W, next-symbol (because "b"/"m" is easy for mvmnt)
   '("m" . meow-next-word)   ;; moved from "w", mark-word
   '("M" . meow-next-symbol) ;; moved from "W", mark-symbol
   ;; N Directional key moved to the bottom
   '("o" . meow-block)
   '("O" . meow-to-block)
   '("p" . meow-prev)
   '("P" . meow-prev-expand)
   '("q" . meow-quit)
   '("Q" . ri/quit-temp-window)
   ;; '("Q" . meow-goto-line) ;; move to " : "
   '("r" . meow-replace)
   '("R" . meow-swap-grab)
   ;; '("s" . meow-search) ;; move to F, replace with directional keys
   ;; S Directional key moved to the bottom
   ;; T Directional key moved to the bottom
   '("u" . meow-undo)
   '("U" . meow-undo-in-selection)
   '("v" . meow-visit)
   ;; '("w" . meow-next-word) ;; swap with m, mark-word/symbol
   ;; '("W" . meow-next-symbol)
   '("w" . meow-mark-word)   ;; moved from "m", mark-word
   '("W" . meow-mark-symbol) ;; moved from "M", mark-symbol
   '("x" . meow-save)
   '("X" . meow-sync-grab)
   '("y" . meow-yank)
   '("z" . meow-pop-selection)
   '("'" . repeat)
   '("/" . ri/scroll-down-half-page) ;; new keys
   '("?" . ri/scroll-up-half-page)   ;; new keys
   ;; '("<escape>" . ignore)

   '("@" . meow-universal-argument)

   ;; Directional keys:

   ;; <-  ^  v  ->
   '("h" . meow-left)
   '("H" . meow-left-expand)
   '("t" . meow-prev)
   '("T" . meow-prev-expand)
   '("n" . meow-next)
   '("N" . meow-next-expand)
   '("s" . meow-right)
   '("S" . meow-right-expand)

   ;; ^  <-  v  ->
   ;; '("h" . meow-prev)
   ;; '("H" . meow-prev-expand)
   ;; '("t" . meow-left)
   ;; '("T" . meow-left-expand)
   ;; '("n" . meow-next)
   ;; '("N" . meow-next-expand)
   ;; '("s" . meow-right)
   ;; '("S" . meow-right-expand)

   ;; ^  /  <-  ->  v
   ;; '("h" . meow-left)
   ;; '("H" . meow-left-expand)
   ;; '("t" . meow-right)
   ;; '("T" . meow-right-expand)
   ;; '("n" . meow-prev)
   ;; '("N" . meow-prev-expand)
   )
  (meow-global-mode 1))

(-setup meow
  (:require-self)
  (:option meow-use-cursor-position-hack t   ; insert before/after
           meow-keypad-leader-dispatch "C-c" ; keypad support local temp maps (?)
           ;; meow-replace-state-name-list '((normal . "<N>") ; visuals
           ;;                                (motion . "<M>")
           ;;                                (keypad . "<K>")
           ;;                                (insert . "<I>")
           ;;                                (beacon . "<B>"))
           meow-replace-state-name-list '((normal . "[N]") ; visuals
                                          (motion . "[M]")
                                          (keypad . "[K]")
                                          (insert . "[I]")
                                          (beacon . "[B]"))
           )
  (ri/meow-setup)

  ;; --- Auto insert mode ---

  (let ((modes '(vterm-mode
                 eshell-mode)))
    (dolist (m modes)
      (add-to-list 'meow-mode-state-list `(,m . insert))))

  ;; enter insert mode after creating new org heading
  (add-hook 'org-insert-heading-hook 'meow-insert)

  ;; --- Exiting insert mode ---

  (defun ri/meow-exit-all-and-save ()
    "Exit insert mode, then save buffer."
    (interactive)
    ;; (execute-kbd-macro (kbd "<escape>"))
    (meow-insert-exit)
    (when (buffer-modified-p (current-buffer))
      (save-buffer)))

  (meow-define-keys 'insert
    '("C-g" . meow-insert-exit)
    '("C-M-g" . ri/meow-exit-all-and-save))

  ;; --- TODO: Ignoring SPC ---

  (defvar ri/meow-SPC-ignore-list
    '(Info-mode
      gnus-summary-mode
      gnus-article-mode
      w3m-mode)
    "Disable meow-keypad in these modes."))

;;;; Avy:

(-setup avy
  (leader-bind
    "j" 'avy-goto-char-timer
    "J" 'avy-goto-line)
  (:option avy-timeout-seconds 0.3
           avy-keys (mapcar #'string-to-char
                            (split-string "a o e u h t n s k b"))))

;;;; Jinx - TODO: move

;; Spellchecking


;; locally installed

(setup jinx
  (:require-self)
  (:hook-into org-mode-hook markdown-mode-hook text-mode-hook)
  (:global "M-$" jinx-correct
           "C-M-$" jinx-languages))

;;;; Fontawesome - TODO: move

(-setup fontawesome
  ;; vertico variant
  (defun vertico-fontawesome ()
    (interactive)
    (require 'vertico)
    (insert
     (cdr
      (assoc
       (completing-read "Font awesome: " (fontawesome--construct-candidates))
       (fontawesome--construct-candidates)))))
  (:autoload vertico-fontawesome))

;;;; end:

(provide 'mod-old-keyboard)
;;; mod-old-keyboard.el ends here
