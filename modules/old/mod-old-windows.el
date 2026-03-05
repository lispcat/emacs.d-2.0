;;; mod-old-windows.el --- window management configuration  -*- lexical-binding: t; -*-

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

;; This module configures and extends Emacs window management.

;;; Code:

;;;; Ace-window:

;; Efficiently switch between Emacs windows.
;; Repo: https://github.com/abo-abo/ace-window

(-setup ace-window
  (:global "M-o" #'ace-window)
  (:option aw-scope 'frame                    ; selectable scope
           aw-keys '(?a ?o ?e ?u ?h ?t ?n ?s) ; possible keys
           ))

;;;; Leader: w

(leader-bind
  "w" '(:ignore t :wk "window")
  "wh" '(hydra-window/body         :wk "Hydra")
  "wd" '(delete-window             :wk "delete")
  "w=" '(balance-windows           :wk "balance-ratio")
  "wa" '(balance-windows-area      :wk "balance-size")
  "wv" '(split-window-horizontally :wk "split-h")
  "ws" '(split-window-vertically   :wk "split-v")
  "wp" '(windmove-up               :wk "select-up")
  "wn" '(windmove-down             :wk "select-down")
  "wf" '(windmove-right            :wk "select-right")
  "wb" '(windmove-left             :wk "select-left")
  "wm" '(switch-to-minibuffer      :wk "select-minibuffer"))

;;;; Hydra: window

(defhydra hydra-window ()
  "
Movement^^        ^Split^         ^Switch^		^Resize^
----------------------------------------------------------------
_h_ ←       	_v_ertical    	_b_uffer		_q_ X←
_j_ ↓        	_x_ horizontal	_f_ind files	_w_ X↓
_k_ ↑        	_z_ undo      	_a_ce 1		_e_ X↑
_l_ →        	_Z_ reset      	_s_wap		_r_ X→
_F_ollow		_D_lt Other   	_S_ave		max_i_mize
_SPC_ cancel	_o_nly this   	_d_elete
"
  ("h" windmove-left)
  ("j" windmove-down)
  ("k" windmove-up)
  ("l" windmove-right)
  ("q" hydra-move-splitter-left)
  ("w" hydra-move-splitter-down)
  ("e" hydra-move-splitter-up)
  ("r" hydra-move-splitter-right)
  ("b" helm-mini)
  ("f" helm-find-files)
  ("F" follow-mode)
  ("a" (lambda ()
         (interactive)
         (ace-window 1)
         (add-hook 'ace-window-end-once-hook
                   'hydra-window/body)))
  ("v" (lambda ()
         (interactive)
         (split-window-right)
         (windmove-right)))
  ("x" (lambda ()
         (interactive)
         (split-window-below)
         (windmove-down)))
  ("s" (lambda ()
         (interactive)
         (ace-window 4)
         (add-hook 'ace-window-end-once-hook
                   'hydra-window/body)))
  ("S" save-buffer)
  ("d" delete-window)
  ("D" (lambda ()
         (interactive)
         (ace-window 16)
         (add-hook 'ace-window-end-once-hook
                   'hydra-window/body)))
  ("o" delete-other-windows)
  ("i" ace-maximize-window)
  ("z" (progn
         (winner-undo)
         (setq this-command 'winner-undo)))
  ("Z" winner-redo)
  ("SPC" nil))

;;;; end:

(provide 'mod-old-windows)
;;; mod-old-windows.el ends here
