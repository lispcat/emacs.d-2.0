;;; init.el --- main emacs init file                 -*- lexical-binding: t; -*-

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

;; This is the main Emacs configuration file loaded at startup.
;; This will run after early-init.el. Various features will be initialized.

;;; Contents:

;; - load-path
;; - helper functions
;; - prereqs
;; - custom-file
;; - package manager
;; - modules

;;; Code:

;; -- Load-path --

(defun ri/add-to-load-path-recursively (path)
  "Add PATH and all its subdirs to the `load-path'."
  (when path
    (let ((default-directory path))
      (normal-top-level-add-to-load-path '("."))
      (normal-top-level-add-subdirs-to-load-path))))

(ri/add-to-load-path-recursively emacs/init-dir)
(ri/add-to-load-path-recursively emacs/modules-dir)

;; -- Init modules --

(require 'init-helper-functions)  ; provides +safe-progn and more
(require 'init-package-manager)   ; initializes package manager
(require 'init-setup-macro)       ; installs and configures setup.el
(+require 'init-no-littering) ; installs and initializes no-littering
(+require 'init-dependencies) ; installs packages needed for modules

;; -- Modules --

(message "> Loading modules...")

;; Original ordering:
;; - buffers
;; - history
;; - windows
;; - files
;; - misc
;; - keyboard
;; - completion
;; - ide
;; - org
;; - latex
;; - workspaces
;; - programs
;; - ui
;; - misc
;; - todo
;; New general structure:
;; - Generic:
;;   - completion, frameworks
;; - Overarching, wide-influencing:
;;   - keyboard, workspaces, UI
;; - Specific but widely-used built-in features:
;;   - history
;; - Specific but general mechanics:
;;   - buffers, windows
;; - specific programs, not too specific:
;;   - org, dired
;; - specific programs:
;;   - terminal
;; - Workflows:
;;   - ide, org-roam
;; - rest
;; - (move workflows like ide's higher?)
;; New general structure 2:
;; - Wide-influencing: completion, frameworks
;; - Generic: keyboard, UI, workspaces
;; - Core function: history
;; - Core attributes: buffers, windows
;; - Wide programs: org, dired
;; - Specific programs: terminal
;; - Activities: ide, code
;; - Workflows: org-roam, org-agenda

;; generic
(+require 'mod-old-completion)

;; overarching
(+require 'mod-old-keyboard)
(+require 'mod-old-workspaces)

;; built-in mechanics
(+require 'mod-old-history)
(+require 'mod-old-buffers)
(+require 'mod-old-windows)
(+require 'mod-old-ui)

;; built-in programs
(+require 'mod-old-files)

;; external programs
(+require 'mod-old-programs)

;; org workflows
(+require 'mod-old-org)

;; code workflows
(+require 'mod-old-ide)
(+require 'mod-old-latex)

;; ;; misc
(+require 'mod-old-misc)
(+require 'mod-old-todo)

(message "> End of loading modules.")

;; -- Custom-file --

(add-hook 'after-init-hook
          (lambda ()
            (when (file-exists-p custom-file)
              (load custom-file))))

;; -- End --

(provide 'init)
;;; init.el ends here
