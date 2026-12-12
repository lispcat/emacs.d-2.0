;;; mod-old-programs.el --- TODO                         -*- lexical-binding: t; -*-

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

;; TODO

;;; Code:

(-setup eat
  (:option eat-term-name "xterm-256color"
           eat-kill-buffer-on-exit t)
  ;; :defer-config
  ;; (setq eat-shell (concat (or explicit-shell-file-name
  ;;                             (getenv "ESHELL")
  ;;                             shell-file-name)
  ;;                         " -c tmux"))
  (:global "C-c i a" eat)
  (:with-map eat-semi-char-mode-map
    (:bind "M-o" ace-window))
  ;; fix for zsh integration
  (:when-loaded
    (:option eat-term-shell-integration-directory
             (replace-regexp-in-string
              "/straight/build/eat"
              "/straight/repos/eat"
              eat-term-shell-integration-directory
              t                         ; fixedcase
              t                         ; literal, replace last match only
              )))
  ;; (with-eval-after-load 'tramp
  ;;   (defun eat-tramp ()
  ;;     (interactive)
  ;;     (let ((eat-shell "/usr/bin/env bash")))))
  )

(-setup ghostel
  (:global "C-c i g" ghostel))

(setup eshell
  (:global "C-c i e" eshell))

(-setup magit
  ;; :preface (elpaca transient) ; hack: magit needs newer version
  (:option magit-display-buffer-function #'magit-display-buffer-same-window-except-diff-v1)
  (:global "C-c v" magit))

(-setup pdf-tools
  (:when-loaded
    (pdf-loader-install)))

(-setup elfeed
  ;; set `elfeed-feeds' to all files in `+elfeed-feeds-dir'.
  (:when-loaded
    (defvar +elfeed-feeds-dir "~/feeds")
    (defun +elfeed-feeds-update-var ()
      (interactive)
      (setq elfeed-feeds
            (mapcar (lambda (s) (concat "file:" s))
                    (directory-files +elfeed-feeds-dir t
                                     directory-files-no-dot-files-regexp))))
    ;; run `+elfeed-feeds-update-var' before running `elfeed-update'
    (advice-add #'elfeed-update :before #'+elfeed-feeds-update-var)))


(provide 'mod-old-programs)
;;; mod-old-programs.el ends here
