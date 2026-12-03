# MoneyFormat для Oracle APEX

Oracle APEX **26.2.2**.

[Read in English](README.md)

## Установка импортом SQL

1. Скачайте [item_type_plugin_moneyformat.sql](item_type_plugin_moneyformat.sql).
2. Откройте целевое приложение и перейдите в **Shared Components → Plug-ins → Import**.
3. Выберите SQL-файл. Если APEX предложит указать тип файла, выберите **Plug-in** и нажмите **Next**.
4. Подтвердите целевое приложение и завершите импорт. Убедитесь, что **MoneyFormat** появился в списке **Plug-ins**. AutoNumeric уже включён в установщик.

## Как пользоваться MoneyFormat

1. В **Page Designer** добавьте элемент страницы и выберите **MoneyFormat** в свойстве **Type**.
2. Укажите имя и подпись элемента, например `P2_AMOUNT` и **Сумма**.
3. Настройте разделители.

   | Атрибут | Назначение | Пример |
   | --- | --- | --- |
   | Decimal Character | Символ между целой и дробной частью. | **Comma** |
   | Digit Group Separator | Символ между группами разрядов. Пустое значение отключает группировку. | **Space** |
   | Decimal Character Alternative | Дополнительный символ, который можно набрать как десятичный разделитель. | `.` |
   | Decimal Places | Количество знаков после запятой от 0 до 10. По умолчанию 2. | **2** |

4. Сохраните и запустите страницу. С этими настройками при вводе `1234.56` поле покажет `1 234,56`. Укажите разные символы для всех заданных разделителей. Сохранённые значения и поля в режиме чтения форматируются по тем же настройкам.

Если значение сохраняется в столбец Oracle типа `NUMBER`, проверьте, что приходит в состояние сессии. Если значение содержит разделители, удалите разделитель групп и явно укажите десятичный разделитель при преобразовании в число.

## Как восстановить плагин из исходников

1. В **Shared Components → Plug-ins → Create → From Scratch** создайте плагин типа **Item Type** с именем **MoneyFormat** и статическим ID `MONEYFORMAT`.
2. Вставьте [render_item.sql](src/plsql/render_item.sql) в **Source → PL/SQL Code**. Укажите `render_item` в **Callbacks → Render Procedure/Function Name**.
3. В **Supported for** оставьте только **Page Items**. В **Session State → Data Types** выберите **VARCHAR2**. В **Standard Attributes** сначала включите **Is Visible Widget**, затем **Standard Form Element**, **Session State Changeable** и **Has Read Only Attribute**. Сохраните плагин.
4. В **Custom Attributes** создайте атрибуты с областью **Component**.

   | Label | Static ID | Type | Display Value → Return Value |
   | --- | --- | --- | --- |
   | Decimal Character | `decimal-character` | Select List | Period → `.`, Comma → `,` |
   | Digit Group Separator | `digit-group-separator` | Select List | Space → один обычный пробел, Comma → `,`, Period → `.` |
   | Decimal Character Alternative | `decimal-character-alternative` | Text | Символ вводится в Page Designer |
   | Decimal Places | `decimal-places` | Select List | Добавьте значения от `0` до `10` как подписи и возвращаемые значения. По умолчанию `2`. |

   Как и в экспорте, оставьте атрибуты необязательными. Если **Decimal Character** не задан, обработчик использует точку.

5. В **Files → Create File** загрузите [autonumeric.min.js](src/js/autonumeric.min.js). Поле **Directory** оставьте пустым.
6. Проверьте ввод и отправку значения на тестовой странице. Затем выберите **Export Plug-in**, чтобы получить новый SQL-установщик.

## Лицензия AutoNumeric

[AutoNumeric](https://github.com/autoNumeric/autoNumeric) 4.6.0 распространяется по лицензии MIT. Полный текст лицензии и уведомление об авторских правах включены в [autonumeric.min.js](src/js/autonumeric.min.js) и в копию JavaScript внутри установщика.

<table>
	<tr>
		<td valign="center" width="49%"><img src="https://github.com/Ruslan-Shevyrev/Ruslan-Shevyrev/blob/main/logoRS/logo_mini.gif" title="logo"></td>
		<td valign="center" width="49%"><img src="https://github.com/Ruslan-Shevyrev/Ruslan-Shevyrev/blob/main/logoRS/logoRS_FULL.png" title="RuslanShevyrev"></td>
	</tr>
</table>
