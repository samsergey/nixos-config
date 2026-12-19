;;; proofread.el --- Проверка текста с помощью LLM -*- lexical-binding: t; -*-

;;; Commentary:

;; Команды проверки выделенного фрагмента и TeX-параграфа.
;; Для выполнения запросов используется gptel.

;;; Code:

(require 'gptel)
(require 'markdown-mode)
(require 'subr-x)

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

(defvar my/llm-proofread-prompt-file nil
  "Путь к файлу системной инструкции для редактуры.")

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
  (unless (and (stringp my/llm-proofread-prompt-file)
		      (not (string-empty-p my/llm-proofread-prompt-file)))
	   (user-error "Не задан my/llm-proofread-prompt-file"))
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

(defun my/llm-proofread-paragraph ()
  "Проверить TeX-параграф, в котором находится точка.

Параграфом считаются строки между пустыми строками.
Строка, содержащая только пробелы или табуляции, считается пустой."
  (interactive)
  (let ((bounds
         (save-excursion
           (beginning-of-line)
           (when (looking-at-p "[ \t]*$")
             (user-error "Курсор находится на пустой строке"))
           ;; Найти начало параграфа.
           (while (and (not (bobp))
                       (save-excursion
                         (forward-line -1)
                         (not (looking-at-p "[ \t]*$"))))
             (forward-line -1))
           (let ((beg (point)))
             ;; Найти конец параграфа.
             (while (and (not (eobp))
                         (not (looking-at-p "[ \t]*$")))
               (forward-line 1))
             (cons beg (point))))))
    (my/llm-proofread-region (car bounds) (cdr bounds))))

(provide 'proofread)
;;; proofread.el ends here
