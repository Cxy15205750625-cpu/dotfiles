;;; -*- lexical-binding: t; -*-

;; 包管理
;; 缺少软件包时，用 M-x package-install 手动安装。
(require 'package)
(setq package-archives
      '(("gnu"    . "https://elpa.gnu.org/packages/")
        ("nongnu" . "https://elpa.nongnu.org/nongnu/")
        ("melpa"  . "https://melpa.org/packages/")))
(package-initialize)

;; 初始化软件包后再加载 .custom， 放这个文件是因为 emacs 会乱改.emacs . 加载后找到要用的主题。
(setq custom-file "~/.emacs.custom")
(load custom-file t)

;; Max the frame.
(add-to-list 'initial-frame-alist
             '(fullscreen . fullboth))

;; 禁用之前启用的主题, use new.
(mapc #'disable-theme custom-enabled-themes)

(setq modus-vivendi-palette-overrides
      '((bg-main "#242424")
        (bg-dim "#2C2C2C")))
(load-theme 'modus-vivendi t)

;; font
(add-to-list 'default-frame-alist '(font . "SF Mono-20"))
(set-face-attribute 'variable-pitch nil :family "SF Mono")
(set-face-attribute 'fixed-pitch nil :family "SF mono")
(add-hook 'text-mode-hook #'variable-pitch-mode)

;; windows size
(add-to-list 'default-frame-alist '(width . 135))
(add-to-list 'default-frame-alist '(height . 30))

;; 图形界面隐藏工具栏、菜单栏和滚动条。
(when (display-graphic-p)
  (tool-bar-mode -1)
  (menu-bar-mode -1)
  (scroll-bar-mode -1))

;; 行号、当前行高亮与光标
(global-display-line-numbers-mode 1)
(setq display-line-numbers-type 'relative)
;; 行号样式
(set-face-attribute 'line-number nil
                    :height 0.85)

(set-face-attribute 'line-number-current-line nil
                    :height 0.85
                    :weight 'normal
                    :background 'unspecified)
(dolist (face '(line-number line-number-current-line fringe))
  (set-face-background face (face-background 'default)))
(setq-default display-line-numbers-width 6)

;; 方块光标。想用 2 像素宽的竖线，可以改为 '(bar . 2)。
(setq-default cursor-type 'box)

;; 图形界面使用白色光标，lolipop 沿用这个颜色。
(when (display-graphic-p)
  (add-to-list 'default-frame-alist '(cursor-color . "#FFFFFF"))
  (set-frame-parameter nil 'cursor-color "#FFFFFF"))

;; 只在选中的窗口显示光标，设置闪烁延迟和间隔。
(setq cursor-in-non-selected-windows nil
      blink-cursor-interval 0.6
      blink-cursor-delay 0.3)
(blink-cursor-mode 1)

;; 自动保存与备份
(auto-save-visited-mode 1)
(setq auto-save-visited-interval 2)

;; 空闲 15 秒或每 100 次输入事件生成恢复副本，可用 M-x recover-file 恢复。
(setq auto-save-timeout 15
      auto-save-interval 100)

;; 将恢复副本和版本备份分别放在 var/auto-save/ 和 var/backup/。
(let* ((base (expand-file-name "var/" user-emacs-directory))
       (auto-dir (expand-file-name "auto-save/" base))
       (backup-dir (expand-file-name "backup/" base)))
  (make-directory auto-dir t)
  (make-directory backup-dir t)
  (setq auto-save-file-name-transforms `((".*" ,auto-dir t))
        backup-directory-alist `(("." . ,backup-dir))
        backup-by-copying t      ; 复制文件来备份，保留原文件的链接
        version-control t        ; 保留多版本 foo.txt.~1~
        kept-new-versions 5
        kept-old-versions 1
        delete-old-versions t))


;; Company 补全
;; 装好 company 后才启用补全。
(require 'company nil t)

(when (featurep 'company)
  ;; 候选来自当前模式的 CAPF 和缓冲区中出现过的词。
  (setq company-idle-delay 0.2            ; 停 0.2 秒自动弹
        company-minimum-prefix-length 1   ; 打 1 个字符就弹
        company-selection-wrap-around t
        company-show-numbers t
        company-tooltip-align-annotations t
        company-backends '((company-capf company-dabbrev-code)
                           company-dabbrev))
  
;; 使用 Tab 确认补全，回车保持原有功能
(with-eval-after-load 'company
  (define-key company-active-map (kbd "RET") nil)
  (define-key company-active-map (kbd "<return>") nil)
  (define-key company-active-map (kbd "TAB") #'company-complete-selection)
  (define-key company-active-map (kbd "<tab>") #'company-complete-selection))
  (global-company-mode 1)

  ;; 编程模式里的 TAB 有候选时接受补全，否则先缩进再触发补全。
  (defun my/tab-complete ()
    "TAB：有候选就接受；否则缩进后弹出补全。"
    (interactive)
    (if (company-active-p)
        (company-complete-selection)
      (indent-for-tab-command)
      (company-complete)))
  (define-key prog-mode-map (kbd "TAB") #'my/tab-complete)

  ;; 在候选框里用 C-n 和 C-p 上下选。
  (define-key company-active-map (kbd "C-n") #'company-select-next)
  (define-key company-active-map (kbd "C-p") #'company-select-previous))

(unless (featurep 'company)
  (message "company 未安装：联网后执行 M-x package-install RET company RET"))

;;Vim
(require 'evil)
(evil-mode 1)

;; lolipop 光标动画
;; 使用本机编译的 macOS 模块，编译步骤见包目录里的 README。
(add-to-list 'load-path "~/.emacs.d/site-lisp/lolipop")
(require 'lolipop-mode)
(lolipop-mode 1)

;; Magit 缓冲区禁用光标动画，避免重绘时闪烁。
(setq lolipop-filter-modes '(magit-mode magit-status-mode))

;; Ido 用于交互式选择文件和缓冲区。
(ido-mode 1)
(ido-everywhere 1)

;; open mit-scheme
(setq scheme-program-name "/opt/homebrew/bin/mit-scheme")
(put 'downcase-region 'disabled nil)
