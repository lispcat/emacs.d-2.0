;;; init-no-littering.el --- init modules - no-littering  -*- lexical-binding: t; -*-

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

;; This init module installs and initializes the no-littering package.
;; This ensures various programs wont litter files across the filesystem.

;;; Code:

(-setup no-littering
  (:option auto-save-default nil        ; don't autosave all file buffers
           backup-by-copying t)         ; safer backups

  ;; Dont litter project folders with backup files
  (let ((backup-dir (no-littering-expand-var-file-name "backup/")))
    (make-directory backup-dir t)
    (:option backup-directory-alist
             `(("\\`/tmp/" . nil)
               ("\\`/dev/shm/" . nil)
               ("." . ,backup-dir))))

  ;; Tidy up auto-save files
  (let ((auto-save-dir (no-littering-expand-var-file-name "auto-save/")))
    (make-directory auto-save-dir t)
    (:option auto-save-file-name-transforms
             `(("\\`/[^/]*:\\([^/]*/\\)*\\([^/]*\\)\\'"
                ,(concat (file-name-as-directory temporary-file-directory) "\\2") t)
               ("\\`/tmp\\([^/]*/\\)*\\(.*\\)\\'" "\\2")
               ("\\`/dev/shm\\([^/]*/\\)*\\(.*\\)\\'" "\\2")
               ("." ,auto-save-dir t)))))

(provide 'init-no-littering)
;;; init-no-littering.el ends here
