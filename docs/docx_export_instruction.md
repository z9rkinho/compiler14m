# Инструкция: экспорт отчета в DOCX

## Что нужно
1. Windows с установленным Microsoft Word.
2. PowerShell (обычный или Developer PowerShell).
3. Проект в папке `compiler`.

## Быстрый запуск
1. Откройте PowerShell в корне проекта `compiler`.
2. Выполните:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\export_report_docx.ps1
```

3. Готовый файл появится по пути:

```text
docs\course_report_variant14.docx
```

## Запуск с другим входом/выходом

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\export_report_docx.ps1 -Source "docs/course_report_variant14.md" -Output "docs/report_final.docx"
```

## Что делает скрипт
1. Открывает `docs/course_report_variant14.md`.
2. Создает документ Word.
3. Применяет базовое оформление под печать:
4. Times New Roman 14, межстрочный 1.5.
5. Поля: 30/15/20/20 мм.
6. Заголовки H1/H2/H3 из markdown.
7. Блоки кода шрифтом Consolas 11.
8. Добавляет нумерацию страниц.
9. Сохраняет `.docx` в `docs`.

## Если возникает ошибка COM/Word
1. Закройте все окна Word и повторите запуск.
2. Проверьте, что Word установлен и активирован.
3. Запустите PowerShell от имени пользователя, где установлен Word.
