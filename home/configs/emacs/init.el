(load "/etc/nixos/modules/emacs/site-start.el")

(message "Начало загрузки конфигурации init.el")

;; ======================================================================
;; БЛОК 1: УТИЛИТЫ РЕДАКТИРОВАНИЯ (МЫШЬ, MULTIPLE CURSORS, BEACON)
;; ======================================================================
(message "Блок 1: утилиты редактирования...")

(mouse-avoidance-mode 'cat-and-mouse)

(defun turn-on-mouse (&optional frame)
  "Making touchpad more handy."
  (interactive)
  (let ((inhibit-message t) (default-directory "~"))
    (shell-command "synclient TouchpadOff=0")))

;; Highlight the cursor whenever the window scrolls.
(use-package beacon
  :config
  (beacon-mode 1))

(use-package hl-todo
  :ensure nil
  :config
  ;; Включаем глобальный режим для всех подходящих буферов
  (global-hl-todo-mode 1)
  (add-hook 'TeX-update-style-hook #'hl-todo-mode))

(use-package move-text
  :ensure nil
  :config
  (move-text-default-bindings))

(use-package darkroom
  :ensure nil)

;; ======================================================================
;; БЛОК 2: ТЕМА ОФОРМЛЕНИЯ И ШРИФТЫ (THEME & STYLES)
;; ======================================================================
(message "Блок 2: тема оформления и шрифты...")

;; 1. Добавляем путь к репозиторию в load-path
;; (setq elegant-emacs-path
;;       (expand-file-name "elegant-emacs" user-emacs-directory))
;; (add-to-list 'load-path elegant-emacs-path)
;; (add-to-list 'custom-theme-load-path elegant-emacs-path)

(require 'elegant) 
(load-theme 'elegant-dark t)

(defface my-section-3-face
  '((t (:inherit 'default :height 1.1 :foreground "gold")))
  "Раздел"
  :group 'my-custom-group)

(defface my-section-2-face
  '((t (:inherit 'my-section-3-face :height 1.1)))
  "Раздел"
  :group 'my-custom-group)

(defface my-section-1-face
  '((t (:inherit 'my-section-2-face :height 1.1)))
  "Раздел"
  :group 'my-custom-group)

(defface my-keyword-face
  '((t (:family "mono" :foreground "SlateGray3")))
  "Раздел"
  :group 'my-custom-group)

(set-face-attribute 'font-lock-string-face nil
                    :foreground "gold"
                    :weight 'normal
                    :family "mono")

(set-face-attribute 'font-lock-doc-face nil
                    :foreground "yellow3"
                    :weight 'normal
                    :height 0.8
                    :family "DejaVu Sans Mono")

(set-face-attribute 'font-lock-keyword-face nil
                    :inherit 'my-keyword-face)

(set-face-attribute 'font-lock-variable-name-face nil
		    :family "mono"
		    :weight 'normal
                    :foreground "green")

(set-face-attribute 'font-lock-constant-face nil
                    :family "sans"
		    :weight 'normal
                    :foreground "lime green")

(set-face-attribute 'font-lock-type-face nil
                    :foreground "chocolate2"
                    :weight 'bold)

(set-face-attribute 'font-lock-function-name-face nil
                    :weight 'bold)

(set-face-attribute 'font-lock-builtin-face nil
                    :foreground "chocolate3"
                    :weight 'semi-bold)

(set-face-attribute 'minibuffer-prompt nil
		    :foreground "orange")

(defun my/minibuffer-text-color ()
  (face-remap-add-relative 'default :foreground "light green"))

(add-hook 'minibuffer-setup-hook #'my/minibuffer-text-color)


;; ======================================================================
;; БЛОК 3: LuaLaTeX
;; ======================================================================
(message "Блок 3: среда LaTeX...")

(use-package tex
  :ensure auctex
  :mode ("\\.tex\\'" . LaTex-mode)
  :init
  ;; Базовые настройки парсинга для ускорения работы с файлами
  (setq TeX-auto-save t
        TeX-parse-self t
        TeX-master nil)

  ;; Жестко задаем современный движок LuaLaTeX по умолчанию
  (setq TeX-engine 'luatex)

  ;; Настройки RefTeX для мгновенной работы со ссылками и цитатами
  (setq reftex-plug-into-AUCTeX t)
  
  :hook
  ;; Включаем только RefTeX при открытии файлов документов
  ((LaTeX-mode-hook . turn-on-reftex)
   (LaTeX-mode-hook . reftex-mode))

  :config
  ;; Оптимизация: отключаем тяжелый фоновый опрос для экономии процессора
  (setq TeX-show-compilation nil)
  (global-visual-line-mode 1)
  (global-visual-wrap-prefix-mode 1)
  (setq TeX-newline-function 'newline-and-indent)
  (setq-default TeX-output-dir "build")
  (with-eval-after-load 'tex
    (add-to-list 'TeX-command-list
		 '("LuaLatexMk" "latexmk -outdir=build -lualatex %s" TeX-run-TeX nil t
                   :help "Run latexmk with LuaLaTeX"))
    )
  )

(use-package latex
  :ensure auctex
  :bind (:map LaTeX-mode-map
              ("C-c C-a" . (lambda ()
                             (interactive)
                             (TeX-command "LuaLatexMk" 'TeX-master-file)))))

(use-package reftex
  :hook ((LaTeX-mode . turn-on-reftex)
         (latex-mode . turn-on-reftex))
  :config
  (setq reftex-section-levels '(("sect" . 2))))

;; (with-eval-after-load 'reftex
;;   (add-to-list 'reftex-index-macros
;;                '("\\gls" "gls" ?g "gls" nil nil)))

(setq reftex-index-macros
      '(("\\gls{*}" "glo" ?g "" nil nil)))

(add-hook 'LaTeX-mode-hook
          (lambda ()
            ;; 1. Оставляем только бэкенды для LaTeX и LSP/Capf, убираем dabbrev (обычные слова)
            (setq-local company-backends '(company-capf company-keywords))
            
            ;; 2. Включаем автодополнение только если перед курсором есть символ бэкслеша '\'
            (setq-local company-prefix-by-context
                        '((explicit . t)
                          (inside-comment . nil)
                          (inside-string . nil)
                          ;; Триггер только на символ \
                          (string-match . "\\\\\\w*\\'")))))

(defun my-latex-faces ()
  "Локальное переопределение лиц для буфера LaTeX."
  (face-remap-add-relative 'default :family "sans" :foreground "white")
  (face-remap-add-relative 'font-lock-function-name-face :family "mono" :weight 'normal)
  (face-remap-add-relative 'font-lock-variable-name-face :family "mono")
  (face-remap-add-relative 'font-latex-warning-face :family "mono")
  (face-remap-add-relative 'font-latex-sedate-face :family "mono" :foreground "wheat")
  (face-remap-add-relative 'font-latex-string-face :inherit 'default :foreground "wheat" :height 1.0)
  (face-remap-add-relative 'font-latex-italic-face :inherit 'default :slant 'italic)
  (face-remap-add-relative 'font-latex-bold-face :inherit 'default :weight 'bold)
  (face-remap-add-relative 'font-lock-type-face :inherit 'default :family "sans")
  (face-remap-add-relative 'font-lock-keyword-face :inherit 'my-keyword-face)
  (face-remap-add-relative 'font-latex-math-face :family "mono")
  (face-remap-add-relative 'font-latex-sectioning-0-face :inherit 'my-section-1-face :height 1.1)
  (face-remap-add-relative 'font-latex-sectioning-1-face :inherit 'my-section-1-face)
  (face-remap-add-relative 'font-latex-sectioning-2-face :inherit 'my-section-2-face)
  (face-remap-add-relative 'font-latex-sectioning-3-face :inherit 'my-section-3-face)

  (face-remap-add-relative 'markdown-header-face-1 :inherit 'my-section-1-face)
  (face-remap-add-relative 'markdown-header-face-2 :inherit 'my-section-2-face)
  (face-remap-add-relative 'markdown-header-face-3 :inherit 'my-section-3-face)
  (face-remap-add-relative 'markdown-inline-code-face :inherit 'font-latex-math-face)
  (face-remap-add-relative 'markdown-bold-face :weight 'bold :inherit 'default)
  (face-remap-add-relative 'markdown-italic-face :slant 'italic :inherit 'default)
  (face-remap-add-relative 'markdown-language-keyword-face :family "mono" :foreground "orange")
  (face-remap-add-relative 'markdown-pre-face :family "mono"))

(add-hook 'LaTeX-mode-hook #'my-latex-faces)

;; ======================================================================
;; БЛОК 4: ЯЗЫКИ И LSP (ОБЩИЕ РЕЖИМЫ)
;; ======================================================================
(message "Блок 4: языки и LSP (общие режимы)...")

(use-package flyspell
  :ensure nil ; Встроенный пакет
  :hook ((LaTeX-mode . flyspell-mode)
         (haskell-mode . flyspell-prog-mode)
	 (julia-mode . flyspell-prog-mode))
  :bind (("C-/" . ispell-continue))
  
  :config
  (require 'ispell)   
  
  ;; 1. Указываем Hunspell как основной спеллчекер
  (setq ispell-program-name "hunspell")

  ;; 2. Задаем дефолтный словарь (обычно это первый в списке)
  (setq ispell-dictionary "russian")

  ;; 3. Главный трюк: заставляем Hunspell всегда загружать оба словаря.
  ;;    Флаг -d указывает базовый словарь, а через запятую добавляются остальные.
  (setq ispell-extra-args '("-d" "ru_RU,en_US"))

  ;; 4. Инициализируем параметры (перечитает настройки с учетом extra-args)
  (ispell-set-spellchecker-params)
  (ispell-valid-dictionary-list))

; --------------------------------------------------

(defun my/flycheck-inside-simple-index-p (pos)
  "Находится ли POS внутри простой однострочной команды \\index{...}?"
  (save-excursion
    (save-restriction
      (widen)
      (goto-char pos)
      (let ((line-end (line-end-position))
            found)
        (beginning-of-line)
        (while (and (not found)
                    (re-search-forward
                     "\\\\index{[^{}\n]*}" line-end t))
          (when (and (<= (match-beginning 0) pos)
                     (< pos (match-end 0)))
            (setq found t)))
        found))))

(defun my/flycheck-ignore-languagetool-in-index (err)
  "Скрыть замечание LanguageTool внутри простой команды \\index."
  (when (and (eq (flycheck-error-checker err) 'languagetool)
             (flycheck-error-pos err)
             (my/flycheck-inside-simple-index-p
              (flycheck-error-pos err)))
    ;; Удаляем замечание из списка и не создаём для него подсветку.
    (setq flycheck-current-errors
          (delq err flycheck-current-errors))
    t))

(defun my/flycheck-ignore-languagetool-indentation (err)
  "Скрыть замечание LanguageTool о пробелах в начале строки."
  (let* ((id (flycheck-error-id err))
         ;; В разных версиях ID может быть строкой или парой (ID . subID).
         (rule-id (if (consp id) (car id) id))
         (pos (flycheck-error-pos err)))
    (when (and (eq (flycheck-error-checker err) 'languagetool)
               (equal rule-id "WHITESPACE_RULE")
               pos
               (save-excursion
                 (save-restriction
                   (widen)
                   (goto-char pos)
                   (let ((error-pos (point)))
                     (beginning-of-line)
                     (skip-chars-forward " \t")
                     ;; Начало замечания должно быть внутри отступа.
                     (< error-pos (point))))))
      (setq flycheck-current-errors
            (delq err flycheck-current-errors))
      t)))

;; Локальная проверка текста через LanguageTool и Flycheck.
(use-package flycheck-languagetool
  :ensure nil
  :demand t
  :init
  (setq flycheck-languagetool-url "http://127.0.0.1:8081"
        flycheck-languagetool-language "ru-RU")
  :config
  (flycheck-languagetool-setup)
  (flycheck-add-mode 'languagetool 'LaTeX-mode)

  (defun my/latex-enable-languagetool ()
    "Включить LanguageTool через Flycheck в буфере AUCTeX."
    (condition-case err
        (progn
	  (add-hook 'flycheck-process-error-functions
		    #'my/flycheck-ignore-languagetool-in-index
		    nil t)
	  (add-hook 'flycheck-process-error-functions
		    #'my/flycheck-ignore-languagetool-indentation
		    nil t)
          (flycheck-mode 1)
          (flycheck-select-checker 'languagetool))
      (error
       (message "LanguageTool: не удалось включить проверку: %s"
                (error-message-string err)))))

  (add-hook 'LaTeX-mode-hook #'my/latex-enable-languagetool))

  
(use-package pandoc-mode
  :ensure nil
  :config
  (add-hook 'markdown-mode-hook 'pandoc-mode))

(use-package markdown-mode
  :ensure nil
  :bind (:map markdown-mode-map
              ("C-c C-a" . markdown-export-and-preview)))

(add-hook 'markdown-mode-hook #'my-latex-faces)

(use-package lsp-mode
  :ensure nil
  :hook
  ((haskell-mode . lsp)
   (haskell-mode . lsp-semantic-tokens-mode))
  :config
  (setq lsp-headerline-breadcrumb-enable nil)
  (setq lsp-enable-symbol-highlighting t)
  (setq lsp-semantic-tokens-enable t)
  (setq lsp-semantic-tokens-apply-modifiers t)
  :commands lsp)

(use-package lsp-ui
  :ensure nil
  :config
  (setq lsp-ui-sideline-enable nil)
  (setq lsp-ui-doc-enable nil) 
  :commands lsp-ui-mode)

;; ======================================================================
;; БЛОК 5: HASKELL
;; ======================================================================
(message "Блок 5: Haskell...")
(use-package hindent
  :defer t
  :ensure nil
  :config
  (setq hindent-reformat-buffer-on-save nil))

(use-package haskell-mode
  :defer nil
  :ensure nil
  :hook
  ((haskell-mode . interactive-haskell-mode)
;   (haskell-mode . hasklig-mode)
;   (hasklig-mode . haskell-doc-mode)
   (haskell-mode . interactive-haskell-mode)
   (haskell-mode . hindent-mode)
   (haskell-mode . turn-on-haskell-decl-scan))
  :config
;  (hasklig-mode t)
  :bind
  (("<f5>" . load-and-switch)
   ("<f4>" . other-frame)
   ("\C-cc" . load-and-switch)
   ("\C-cn" . haskell-goto-next-error)
   )
  :custom
   '(haskell-compile-command "ghc -O0 -Wall -ferror-spans -fforce-recomp -c %s")
   '(haskell-interactive-popup-errors t)
   '(haskell-process-auto-import-loaded-modules t)
   '(haskell-process-log t)
   '(haskell-process-path-ghci "ghci")
   '(haskell-process-suggest-remove-import-lines t)
   '(haskell-process-type (quote auto))
   '(haskell-program-name "stack --no-nix repl")
   '(haskell-svg-render-images t)
   '(haskell-decl-scan-add-to-menubar t)
   '(haskell-process-show-debug-tips nil))

;; Сначала базовый настроенный company
(use-package company
  :ensure nil
  :init
  (global-company-mode 1)
  :config
  (setq company-minimum-prefix-length 2
        company-idle-delay 0.1
        company-tooltip-limit 10
        company-selection-wrap-around t))

;; Fuzzy matching with good sorting.
(use-package flx
  :ensure nil)

;; Затем подключаем fuzzy-фильтрацию
(use-package company-fuzzy
  :ensure nil
  :after company
  :hook (company-mode . company-fuzzy-mode)
  :config
  (setq company-fuzzy-sorting-backend 'flx       ; Умная сортировка совпадений
        company-fuzzy-prefix-on-all-backends t  ; Применять fuzzy ко всем бэкендам (LSP)
        company-fuzzy-auto-insert nil           ; Запретить самовольную вставку кода
        company-fuzzy-auto-select nil           ; Запретить автоматическое выделение строки
        company-fuzzy-history-matches-weight 2) ; Поднимать выше то, что вы уже выбирали часто

  (global-company-fuzzy-mode 1))

;; Очищаем бэкенды для Haskell, чтобы исключить текстовый спам из других буферов
(add-hook 'haskell-mode-hook
          (lambda ()
            (setq-local company-backends '(company-capf))))

(setq company-transformers '(company-sort-by-backend-importance))
(setq company-backend-name-transformer nil) 


(defun start-haskell ()
  (interactive)
  (make-frame)
  (other-frame 0)
  (compilation-minor-mode t)
  )

(defun load-and-switch ()
  (interactive)
  (haskell-process-load-file)
  (other-window 1))

(use-package lsp-haskell
 :ensure nil
 :config
 (setq lsp-haskell-process-path-hie "ghcide")
 (setq lsp-haskell-process-args-hie '())
 ;; Comment/uncomment this line to see interactions between lsp client/server.
 (setq lsp-log-io nil))

(with-eval-after-load 'haskell-mode
  (set-face-attribute 'haskell-keyword-face nil :inherit 'my-keyword-face)
  (set-face-attribute 'haskell-constructor-face nil :foreground "chocolate3" :weight 'semi-bold)
  (set-face-attribute 'haskell-definition-face nil :weight 'semi-bold)
  (set-face-attribute 'haskell-operator-face nil :foreground "tan")
  (set-face-attribute 'haskell-pragma-face nil :foreground "indianred3" :weight 'normal)
  (set-face-attribute 'haskell-type-face nil :foreground "chocolate2" :weight 'bold))

(with-eval-after-load 'haskell-interactive-mode
  (set-face-attribute 'haskell-interactive-face-compile-error nil :foreground "red" :weight 'semi-bold :height 125)
  (set-face-attribute 'haskell-interactive-face-compile-warning nil :foreground "darkorange" :slant 'italic :weight 'normal :height 125)
  (set-face-attribute 'haskell-interactive-face-result nil :inherit 'font-lock-string-face :foreground "yellow1" :weight 'semi-bold))

;; ======================================================================
;; БЛОК 6: JULIA
;; ======================================================================
(message "Блок 6: Julia...")

;; 1. Базовый режим для Julia
(use-package julia-mode
  :ensure nil)

;; 2. Интеграция REPL
(use-package julia-repl
  :ensure nil
  :hook (julia-mode . julia-repl-mode)
  :config
  ;; Фокус клавиатуры всегда остается в файле с кодом
  (setq julia-repl-inferior-buffer-give-focus nil)

  ;; Создаем единую команду для F5
  (defun my/julia-save-and-run ()
    "Сохраняет текущий буфер и отправляет его в REPL Julia. 
Если REPL не запущен, сначала запускает его."
    (interactive)
    (when (buffer-modified-p)
        (save-buffer))
      ;; 3. Отправляем весь файл в REPL
    (julia-repl-send-buffer nil)
    (other-window 1))

  ;; Привязываем команду к клавише F5 внутри julia-mode
  (define-key julia-mode-map (kbd "<f5>") #'my/julia-save-and-run))

(set-input-method 'russian-computer)
(reverse-input-method 'russian-computer)
(cua-mode t)

;; ======================================================================
;; Локальная LLM через llama-server.
;; ======================================================================
(use-package gptel
  :ensure nil
  :config
  (setq gptel-model 'Qwen3.5-35B-A3B-UD-Q4_K_XL.gguf
        gptel-backend
        (gptel-make-openai "llama-cpp"
          :protocol "http"
          :host "127.0.0.1:8080"
          :stream t
          :models '(Qwen3.5-35B-A3B-UD-Q4_K_XL.gguf))))

(defun my/llm-proofread-callback (response info)
  "Поместить RESPONSE в отдельный буфер, указанный в INFO."
  (let ((buffer (plist-get info :context)))
    (when (buffer-live-p buffer)
      (with-current-buffer buffer
        (let ((inhibit-read-only t))
          (goto-char (point-max))
          (cond
           ((stringp response)
            (insert response))
           ((null response)
            (insert (format "\nОшибка запроса: %s\n"
                            (plist-get info :status))))
           ((eq response 'abort)
            (insert "\nЗапрос отменён.\n"))))))))

(defvar my/llm-proofread-prompt-file
  (expand-file-name "~/proofread/contexts/v2.txt")
  "Файл системной инструкции для редактуры текста.")

(require 'markdown-mode)

(define-derived-mode my/llm-proofread-mode markdown-mode "LLM-редактура"
  "Режим просмотра ответа LLM на запрос редактуры."
  (visual-line-mode 1)
  (text-scale-set -1)
  (setq buffer-read-only t))

(define-key my/llm-proofread-mode-map (kbd "s") #'gptel-abort)
(define-key my/llm-proofread-mode-map (kbd "q") #'delete-window)

(defun my/llm-proofread-region (beg end)
  "Проверить выделенный текст с инструкцией из отдельного файла."
  (interactive
   (if (use-region-p)
       (list (region-beginning) (region-end))
     (user-error "Сначала выделите фрагмент текста")))
  (require 'gptel)
  (let* ((file (expand-file-name my/llm-proofread-prompt-file))
         (source (buffer-name))
         (text (buffer-substring-no-properties beg end))
         (prompt
          (progn
            (unless (file-readable-p file)
              (user-error "Не удаётся прочитать файл инструкции: %s" file))
            (with-temp-buffer
              (let ((coding-system-for-read 'utf-8))
                (insert-file-contents file))
              (buffer-string)))))
    (when (string-match-p "\\`[ \t\n\r]*\\'" prompt)
      (user-error "Файл инструкции пуст: %s" file))
    (let ((output (generate-new-buffer "*LLM-редактура*")))
      (with-current-buffer output
	(my/llm-proofread-mode)
	(let ((inhibit-read-only t))
	  (insert (format "Источник: %s\nИнструкция: %s\n\nОжидание ответа модели…\n\n"
			  source file))))
      (display-buffer output)
      (gptel-request text
	:buffer output
        :system prompt
        :stream nil
        :context output
        :callback #'my/llm-proofread-callback))))
;; ======================================================================
(message "init.el загружен")
;; ======================================================================

(custom-set-variables
 ;; custom-set-variables was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 '(package-selected-packages nil))

(custom-set-faces
 ;; custom-set-faces was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 )

