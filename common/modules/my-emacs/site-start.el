;;; -*- lexical-binding: t -*-
(message "Начало загрузки конфигурации site-start.el")
;; ======================================================================
;; БЛОК 1: СБОРЩИК МУСОРА И ОПТИМИЗАЦИЯ ЗАГРУЗКИ
;; ======================================================================
(message "Блок 1: сборщик мусора и оптимизация загрузки...")

;; Увеличиваем лимит на старте для быстрой загрузки
(setq gc-cons-threshold (* 100 1024 1024))

(add-hook 'emacs-startup-hook
          (lambda ()
            ;; Возвращаем разумный баланс после старта
            (setq gc-cons-threshold (* 16 1024 1024))
            ;; Оптимизируем чтение из процессов (критично для LSP)
            (setq read-process-output-max (* 1024 1024))))

;; ======================================================================
;; БЛОК 2: Функции
;; ======================================================================
(message "Блок 2: функции...")

(defun reverse-input-method (input-method)
  "Build the reverse mapping of single letters from INPUT-METHOD."
  (interactive
   (list (read-input-method-name "Use input method (default current): ")))
  (if (and input-method (symbolp input-method))
      (setq input-method (symbol-name input-method)))
  (let ((current current-input-method)
        (modifiers '(nil (control) (meta) (control meta))))
    (when input-method
      (activate-input-method input-method))
    (when (and current-input-method quail-keyboard-layout)
      (dolist (map (cdr (quail-map)))
        (let* ((to (car map))
               (from (quail-get-translation
                      (cadr map) (char-to-string to) 1)))
          (when (and (characterp from) (characterp to))
            (dolist (mod modifiers)
              (define-key local-function-key-map
                (vector (append mod (list from)))
                (vector (append mod (list to)))))))))
    (when input-method
      (activate-input-method current))))

;; Перезагрузка конфигурации одной кнопкой
(defun reload-config ()
  "Перезагрузить конфигурационный файл Emacs."
  (interactive)
  (load-file user-init-file))
(global-set-key (kbd "C-c r") 'reload-config)

;; ======================================================================
;; БЛОК 3: Пакеты
;; ======================================================================
(message "Блок 3: Менеджмент пакетов...")

(require 'package)

(add-to-list 'package-archives
	     '("melpa" . "http://melpa.org/packages/") t)
(package-initialize)

(eval-when-compile
  (require 'use-package))

(setq use-package-always-ensure nil)

;; ======================================================================
;; БЛОК 4: Работа с файлами
;; ======================================================================
(message "Блок 4: Работа с файлами...")

(use-package recentf
  :ensure t
  :init
  (setq recentf-save-file (expand-file-name "recentf" user-emacs-directory)
        recentf-max-saved-items 2000
        recentf-max-menu-items 500)
  :config
  (recentf-mode 1)
  (run-at-time nil (* 5 60) 'recentf-save-list)
  :bind
  ("C-x C-r" . recentf-open-files))

(use-package super-save
  :ensure nil
  :config
  (super-save-mode +1)
  ;; Дополнительно: сохранять, если вы просто бездействуете
  (setq super-save-auto-save-when-idle t)
  (setq super-save-idle-duration 10) ; через 10 секунд простоя
  )

;; ======================================================================
;; БЛОК 5: ИНТЕРФЕЙС, ПОВЕДЕНИЕ И ЧИСТОТА (UI & NO JUNK)
;; ======================================================================
(message "Блок 5: интерфейс, поведение и чистота...")

;; Отключаем тяжелые графические элементы до их отрисовки
(setq inhibit-startup-screen t)       ; Отключаем экран приветствия
(setq initial-major-mode 'text-mode)  ; Режим по умолчанию для буфера *scratch*
(setq initial-scratch-message nil)    ; Буфер *scratch* пустой

;; Полное отключение меню, тулбара и скроллбара
(menu-bar-mode -1)
(when (fboundp 'tool-bar-mode) (tool-bar-mode -1))
(when (fboundp 'scroll-bar-mode) (scroll-bar-mode -1))

;; Включаем визуальный перенос строк глобально
(global-visual-line-mode 1)

;; Перенаправляем автосохранения и бэкапы в /tmp, чтобы не сорить в папках
(setq auto-save-file-name-transforms `((".*" ,temporary-file-directory t))
      backup-directory-alist `((".*" . ,temporary-file-directory)))

;; Мелкие удобства для работы и мыши
(fset 'yes-or-no-p 'y-or-n-p)
(put 'downcase-region 'disabled nil)  ; Разрешаем перевод региона в нижний регистр

(setq-default
 whitespace-line-column 60
 whitespace-style '(face lines-tail))

(setq ring-bell-function 'ignore)
(cua-mode 1)

(put 'dired-find-alternate-file 'disabled nil)

(use-package multiple-cursors
  :ensure nil
  :bind
  (("C-S-c C-S-c" . mc/edit-lines)
   ("C-M-."     . mc/mark-next-like-this)
   ("C-M-,"     . mc/mark-previous-like-this)
   ("C-M-a"     . mc/mark-all-like-this)))

;; Тайлинг буферов
(use-package edwina
  :ensure nil
  :config
  ;(setq display-buffer-base-action '(display-buffer-below-selected))
  (edwina-mode 1))

(use-package yaml-mode
  :ensure nil)

(use-package markdown-mode
  :ensure nil)

(use-package nix-mode
  :ensure nil)

(message "site-start.el загружен")
