;;; mod-old-files.el --- files                           -*- lexical-binding: t; -*-

;; Copyright (C) 2026  lispcat

;; Author: lispcat <187922791+lispcat@users.noreply.github.com>
;; Keywords: files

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

;; <todo>

;;; Code:

;;;; Dired:

;; The Emacs file-manager.

(setup dired
  ;; settings
  (:option dired-dwim-target t           ; copy file to other dired window cwd
           dired-auto-revert-buffer t    ; auto update file changes
           dired-switches-in-mode-line 0 ; hide switches in modeline
           dired-listing-switches "-Ahl --group-directories-first -X"
           dired-kill-when-opening-new-dired-buffer t
           dired-mouse-drag-files t     ; drag drop
           )

  ;; dired-mode-map
  (:bind "h" #'dired-up-directory
         "s" #'dired-find-file
         "r" #'dired-sort-toggle-or-edit)

  ;; hide details by default
  (add-hook 'dired-mode-hook #'dired-hide-details-mode)

  ;; use trash if trash executable is found
  (:when-loaded
    (when (executable-find "trash")
      (setc delete-by-moving-to-trash t))))

;;;;; Dired-Launch:

;; Launch files in external applications.
;; TODO: cannot pull? skip...
(-setup dired-launch
  (:load-after dired)
  (:diminish)
  (:option dired-launch-extensions-map
           '(("pptx" ("libreoffice"))
             ("docx" ("libreoffice"))
             ("odt"  ("libreoffice"))
             ("html" ("librewolf"))))
  (:when-loaded
    (dired-launch-enable)))

;;;; Leader: f/d

(setup emacs

  (defvar ri/emacs-config-file
    (directory-file-name
     (expand-file-name "init.el" emacs/root-dir)))

  (defun ri/open-emacs-config ()
    "Open emacs config file."
    (interactive)
    (find-file ri/emacs-config-file))

  (defun ri/open-agenda-file ()
    "Open agenda file."
    (interactive)
    (when-let* ((f (car org-agenda-files)))
      (find-file f)))

  (leader-bind
    "f" '(:ignore t :wk "Files")
    "ff" '(find-file            :wk "find-file")
    "fd" '(consult-dir          :wk "entrypoints")
    "fr" '(consult-recent-file  :wk "recentf")
    "fj" '(dired-jump           :wk "cwd")
    "fp" '(ri/open-emacs-config :wk "emacs-config")
    "fa" '(ri/open-agenda-file  :wk "agenda-file"))

  ;; alias
  (leader-bind
    "d" '(:ignore t :wk "Files")
    "df" '(find-file            :wk "find-file")
    "dd" '(consult-dir          :wk "entrypoints")
    "dr" '(consult-recent-file  :wk "recentf")
    "dj" '(dired-jump           :wk "cwd")
    "dp" '(ri/open-emacs-config :wk "emacs-config")
    "da" '(ri/open-agenda-file  :wk "agenda-file"))
  )

;; end:

(provide 'mod-old-files)
;;; mod-old-files.el ends here
