;;; mod-old-misc.el --- TODO                             -*- lexical-binding: t; -*-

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

;; wah

;;; Code:


;;;; Helpful

;; Improve the Emacs help buffer with more info.
;; https://github.com/Wilfred/helpful

(-setup helpful
  ;; TODO: is this needed?
  ;; (:autoload helpful--bookmark-jump)
  ;; (:option
  ;;  (counsel-describe-function-function . #'helpful-callable)
  ;;  (counsel-describe-variable-function . #'helpful-variable))
  (:global [remap describe-function] #'helpful-callable
           [remap describe-symbol]   #'helpful-symbol
           [remap describe-variable] #'helpful-variable
           [remap describe-command]  #'helpful-command
           [remap describe-key]      #'helpful-key
           "C-h h" #'helpful-at-point
           "C-h M" #'describe-keymap
           "C-h s" #'which-key-show-major-mode
           "C-h S" #'which-key-show-minor-mode-keymap)

  ;; enable scrolling with 'n' and 'p'
  (:bind "n" #'next-line
         "p" #'previous-line))

;;;; Tldr:

;; - Bound in [[leader-s]].

(-setup tldr)

;;;; Leader: D (profiling)

(setup emacs
  (defun ri/profiler-report ()
    "Profiler stop and report."
    (interactive)
    (profiler-stop)
    (profiler-report))

  (leader-bind
    "D" '(:ignore t :wk "Debug")
    "Ds" 'profiler-start
    "Dr" 'ri/profiler-report))

;;;; User:

(setc user-full-name "lispcat"
      user-mail-address "187922791+lispcat@users.noreply.github.com")

;;;; end:

(provide 'mod-old-misc)
;;; mod-old-misc.el ends here
