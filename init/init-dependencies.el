;;; init-dependencies.el --- init module - dependencies for modules  -*- lexical-binding: t; -*-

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

;; This init module installs dependencies needed for various modules.
;; This includes which-key, hydra, and other widely integrated packages.

;;; Contents:

;; - f
;; - s
;; - General
;; - Which-key
;; - Diminish
;; - Hydra
;; - Dash
;; - Exec-path-from-shell
;; - Consult
;; - Consult-dir

;;; Code:

;;;; f

(-setup f)

;;;; s

(-setup s)

;;;; General

(-setup general
  (general-create-definer leader-bind :prefix "C-c"))

;;;; Diminish

(-setup diminish
  (:require-self))

;;;; Which-key

(-setup which-key
  (:diminish)
  (:option* idle-delay 0.3)
  (which-key-mode 1))

;;;; Hydra

(-setup hydra
  (defmacro ri/defhydra-repeat (fn keys)
    "Create a repeatable function FN from a list of KEYS."
    (let* ((fn-hydra (intern (concat (symbol-name fn) "-hydra"))))
      `(defhydra ,fn-hydra ()
         ,@(mapcar (lambda (k)
                     (list k fn))
                   keys)))))

;;;; Dash

(-setup dash
  (:require-self)

  ;; FIXME
  (defun -debug (label)
    "Debugging helper function for dash.el."
    (lambda (m)
      (message "%s: %S" label m)
      m))

  ;; FIXME
  (defmacro -tap (value form)
    "Evaluate FORM with VALUE as its argument, then return VALUE unchanged.
This is the non-anaphoric version - VALUE is passed as an argument to FORM."
    `(let ((val ,value))
       ,form
       val))

  ;; FIXME
  (defmacro --tap (value &rest body)
    "Evaluate BODY with VALUE bound to `it`, then return VALUE unchanged.
  This is the anaphoric version - VALUE is available as `it` in BODY."
    `(let ((it ,value))
       ,@body
       it))

  ;; FIXME
  (defmacro --tap (value &rest body)
    "Evaluate BODY with VALUE bound to `it`, then return VALUE unchanged.
  This is the anaphoric version - VALUE is available as `it` in BODY."
    (declare (debug (form body)) (indent 1))
    (let ((val (make-symbol "value")))
      `(let ((,val ,value))
         (let ((it ,val))
           (ignore it)
           ,@body)
         ,val))))

;;;; Exec-path-from-shell:

(-setup exec-path-from-shell
  (when (or (memq window-system '(pgkt x))
            (daemonp))
    (exec-path-from-shell-initialize)))

;;;; Transient:

;; needed for magit, requires newer version than built-in.
(-setup transient)

;;;; Consult:

;; Search and navigation commands.

(-setup consult
  (:require-self)
  (:global "C-c M-x" consult-mode-command
           ;; Search
           "C-s" consult-line
           "C-S-s" consult-line-multi
           ;; Recentf
           [remap recentf] #'consult-recent-file
           ;; Buffers
           [remap switch-to-buffer] #'consult-buffer
           [remap switch-to-buffer-other-window] #'consult-buffer-other-window
           [remap switch-to-buffer-other-frame] #'consult-buffer-other-frame
           ;; Editing
           "M-y" consult-yank-pop
           "M-S-y" consult-yank-from-kill-ring
           "<f5>" consult-kmacro
           ;; Registers (C-u for window layout!)
           "M-#" consult-register-store  ; store
           "C-M-#" consult-register-load ; load
           ;; Themes
           [remap load-theme] #'consult-theme
           ;; Info
           [remap Info-search] consult-info)

  ;; --- Type: Buffers ---

  ;; exclude some sources
  (:option consult-buffer-sources
           (->> consult-buffer-sources
                (delete 'consult-source-bookmark)
                ;; (delete 'consult--source-recent-file)
                ;; (delete 'consult--source-project-recent-file-hidden)
                ))

  ;; --- Type: Info ---

  ;; info search groups
  (consult-info-define 'elisp "emacs" "elisp" "dash" "cl")
  (consult-info-define 'org "org" "org-ql" "org-super-agenda")
  (consult-info-define "magit")

  ;; --- Type: Registers ---

  ;; improve register preview
  (advice-add #'register-preview :override #'consult-register-window)
  (setc register-preview-delay 0.5)

  ;; --- Narrowing ---

  (:option consult-narrow-key "<"                ; narrowing separator
           consult-async-split-style 'semicolon) ; 2-lvl filter separator

  ;; --- Integration ---

  ;; isearch integration
  (:with-map isearch-mode-map
    (:bind "M-r" consult-isearch-history))

  ;; lsp-mode
  (:with-feature lsp-mode
    (:with-map lsp-mode-map
      (:bind "C-c l e" consult-compile-error)))

  ;; minibuffer history
  (:with-map minibuffer-local-map
    (:bind "M-r" consult-history))

  ;; xref integration
  (:option xref-show-xrefs-function #'consult-xref
           xref-show-definitions-function #'consult-xref)

  ;; prolly not needed:
  ;; projectile.el (projectile-project-root)
  ;; (autoload 'projectile-project-root "projectile")
  ;; (setq consult-project-function (lambda (_) (projectile-project-root)))

  ;; --- Preview: Allowed modes ---

  (add-to-list 'consult-preview-allowed-hooks 'hl-todo-mode)
  (add-to-list 'consult-preview-allowed-hooks 'global-hl-todo-mode)
  (add-to-list 'consult-preview-allowed-hooks 'elide-head-mode)
  (add-to-list 'consult-preview-allowed-hooks 'global-org-modern-mode)

  ;; --- Preview: Delay ---

  ;; default
  (:option consult-preview-key
           '(:debounce 0.05 any))

  ;; custom
  (consult-customize consult-man
                     consult-bookmark
                     consult-xref
                     :preview-key '(:debounce 0.1 any))
  (consult-customize consult-recent-file
                     consult-source-recent-file
                     consult-source-project-recent-file
                     :preview-key '(:debounce 0.3 any))
  (consult-customize consult-ripgrep
                     consult-git-grep
                     consult-grep
                     :preview-key '(:debounce 0.5 any)))

;;;;; Consult-dir

;; Entrypoints for find-file.
;;
;; Binds in leader-f/d heading.
;;
;; #+begin_src elisp

(-setup consult-dir)

;;;; Ensure all are loaded:

(elpaca-wait)

;;;; End:

(provide 'init-dependencies)
;;; init-dependencies.el ends here
