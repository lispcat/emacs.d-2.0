;;; mod-old-buffers.el --- configure buffers             -*- lexical-binding: t; -*-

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

;; This module configures Emacs buffers and their functionality.

;;; Code:

;;;; Autorevert:

(setup autorevert
  (:option auto-revert-verbose nil      ; don't print "Reverting buffer"
           auto-revert-interval 5       ; manual check interval
           global-auto-revert-non-file-buffers t) ; work on non-file buffers
  (global-auto-revert-mode 1))

;;;; Auto-Sudoedit:

(-setup auto-sudoedit
  (:autoload auto-sudoedit-sudoedit))

;;;; Buttonize URLs:

(add-hook 'after-init-hook #'global-goto-address-mode)

;;;; Leader: b

(setup emacs
  (defalias 'ri/last-selected-buffer #'mode-line-other-buffer)
  (leader-bind
    "b" '(:ignore t :wk "Buffer")
    "bb" '(consult-buffer          :wk "switch-to")
    "bk" '(kill-current-buffer     :wk "kill-current")
    "bn" '(next-buffer             :wk "next")
    "bp" '(previous-buffer         :wk "prev")
    "bo" '(ri/last-selected-buffer :wk "last")
    "bs" '(save-buffer             :wk "save")))

;;;; Leader: k

(setup emacs
  (leader-bind
    "k" '(kill-current-buffer :wk "kill-current")))


(provide 'mod-old-buffers)
;;; mod-old-buffers.el ends here
