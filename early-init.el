;;; early-init.el --- first file loaded at startup   -*- lexical-binding: t; -*-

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

;; Upon starting Emacs, early-init.el will be the first file loaded. At this
;; stage, the GUI has yet to load. Here we set the stage for the rest of the
;; config, defining pivotal vars and setting GUI options.

;;; Contents:

;; - General
;; - Paths
;; - UI
;; - Eln-cache
;; - Transparency
;; - Post-init

;;; Code:

(eval-when-compile
  (require 'cl-lib))

;; -- General --

(setq gc-cons-threshold (* 50 1000 1000)) ; lower gc freq
(setq package-enable-at-startup nil)      ; don't load package.el
(setq lsp-use-plists t)                 ; lsp-mode optimization
(setenv "LSP_USE_PLISTS" "true")        ; lsp-mode optimization
(setq load-prefer-newer t)              ; run .el instead of .elc if newer
(setq native-comp-async-report-warnings-errors nil) ; less warnings

;; -- Paths --

(defvar emacs/root-dir user-emacs-directory)

(defmacro ri/defpath (name sub)
  (declare (indent defun))
  `(defvar ,name
     (expand-file-name ,sub emacs/root-dir)))

(ri/defpath emacs/init-dir "init/")
(ri/defpath emacs/local-dir "local/")
(ri/defpath emacs/custom-file "local/custom-vars.el")
(ri/defpath emacs/modules-dir "modules/")
(ri/defpath emacs/resources-dir "resources/")

;; make all state files appear under here
(setq user-emacs-directory emacs/local-dir)

;; save all customizations here
(setq custom-file (expand-file-name "custom-vars.el" emacs/local-dir))

;; save elpa downloads in local dir
(setq package-user-dir (expand-file-name "elpa" emacs/local-dir))

;; -- UI --

;; disable tool bar
(advice-add 'tool-bar-setup :override #'ignore)

(setq
 ;; disable tool bar
 tool-bar-mode nil
 ;; disable menu bar
 menu-bar-mode nil
 ;; disable vertical scroll bar
 scroll-bar-mode nil)

;; customize frame attributes
(setq default-frame-alist
      '(;; disable tool bar
        (tool-bar-lines . 0)
        ;; disable menu bar
        (menu-bar-lines . 0)
        ;; disable vertical scroll bar
        (vertical-scroll-bars)
        ;; allow resizing frame by dragging internal borders, if present
        (drag-internal-border . t)
        ;; box border around buffer+modeline (creates gap)
        ;; (internal-border-width . 13)
        ;; ?
        (fullscreen . maximized)
        ;; set left fringe
        (left-fringe)
        ;; set right fringe
        (right-fringe)
        ;; fix river bar at top issue?
        (undecorated . t)))

;; -- Eln-Cache --

(when (and (fboundp 'startup-redirect-eln-cache)
           (fboundp 'native-comp-available-p)
           (native-comp-available-p))
  ;; change the eln-cache dir for cleanliness
  (startup-redirect-eln-cache
   (convert-standard-filename
    (expand-file-name  "var/eln-cache/" emacs/local-dir))))

;; -- Transparency --

(unless (assoc 'alpha-background default-frame-alist)
  ;; set initial transparency value
  (let ((value 100))
    (add-to-list 'default-frame-alist
                 `(alpha-background . ,value))))

(provide 'early-init)
;;; early-init.el ends here
