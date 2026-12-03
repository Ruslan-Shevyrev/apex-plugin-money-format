# MoneyFormat для Oracle APEX

Oracle APEX **26.2.2**.

[Read in English](README.md)

![Локальное демо MoneyFormat: рубли, доллары, возврат в евро и цена с четырьмя дробными знаками](docs/images/moneyformat-demo.png)

## Установка импортом SQL

1. Скачайте [item_type_plugin_moneyformat.sql](item_type_plugin_moneyformat.sql).
2. Откройте целевое приложение и перейдите в **Shared Components → Plug-ins → Import**.
3. Выберите SQL-файл. Если APEX предложит указать тип файла, выберите **Plug-in** и нажмите **Next**.
4. Подтвердите целевое приложение и завершите импорт. Убедитесь, что **MoneyFormat** появился в списке **Plug-ins**. AutoNumeric уже включён в установщик.

## Как пользоваться MoneyFormat

1. В **Page Designer** добавьте элемент страницы и выберите **MoneyFormat** в свойстве **Type**.
2. Укажите имя и подпись элемента, например `P2_AMOUNT` и **Сумма**.
3. Задайте нужные параметры.

   | Атрибут | Назначение |
   | --- | --- |
   | Format Preset | Готовые форматы **Space and comma** (`1 234,56`) и **Comma and period** (`1,234.56`). Явно заданные разделители переопределяют готовый формат. |
   | Decimal Character | Десятичный разделитель. Пустое значение использует готовый формат или точку. |
   | Digit Group Separator | Разделитель групп. Пустое значение использует готовый формат, если он выбран. **None** отключает группировку даже при выбранном формате. |
   | Decimal Character Alternative | Дополнительный символ для ввода дробной части. Используйте разные символы для всех заданных разделителей. |
   | Decimal Places | От 0 до 10 знаков после запятой с округлением и дополнением нулями. Оставьте пустым, чтобы сохранять введённую точность без дополнения нулями, до 38 дробных знаков. |
   | Currency / Currency Position | Символ или код валюты и его позиция **Prefix** или **Suffix**, например `$1,234.56` или `1 234,56 EUR`. При пустой валюте отображается только сумма. Позиция по умолчанию — **Suffix**. |
   | Minimum Amount / Maximum Amount | Необязательные включительные границы, которые проверяются при отправке страницы. Вводите значения без разделителей групп, с точкой для дробной части, например `1000000.50`. Пустая граница отключает соответствующую проверку. |
   | Negative Amounts | Пустое значение разрешает отрицательные суммы с обычным минусом. **Minus sign** показывает `−1 234,56`, **Parentheses** показывает `(1 234,56)` вне фокуса, **Not allowed** отклоняет отрицательные суммы при отправке. |

4. Сохраните и запустите страницу. Например, выберите **Space and comma**, задайте **Decimal Places** со значением **2** и укажите `EUR` в **Currency**. При вводе `1234,56` поле покажет `1 234,56 EUR`.

В состояние сессии отправляется отображаемый текст. При сохранении в столбец Oracle типа `NUMBER` уберите валюту и разделители групп, учтите скобки у отрицательных сумм и преобразуйте значение с явным десятичным разделителем. Включите выполнение проверок при отправке страницы. Если сохраняете через свой AJAX-процесс, проверьте границы и знак также в нём.

## Как восстановить плагин из исходников

1. В **Shared Components → Plug-ins → Create → From Scratch** создайте плагин типа **Item Type** с именем **MoneyFormat** и статическим ID `MONEYFORMAT`.
2. Вставьте [render_item.sql](src/plsql/render_item.sql) в **Source → PL/SQL Code**. Укажите `render_item` в **Callbacks → Render Procedure/Function Name**, а `validate_item` — в **Validation Procedure Name**.
3. В **Supported for** оставьте только **Page Items**. В **Session State → Data Types** выберите **VARCHAR2**. В **Standard Attributes** сначала включите **Is Visible Widget**, затем **Standard Form Element**, **Session State Changeable** и **Has Read Only Attribute**. Сохраните плагин.
4. В **Custom Attributes** создайте атрибуты с областью **Component**.

   | Label | Static ID | Type | Display Value → Return Value |
   | --- | --- | --- | --- |
   | Decimal Character | `decimal-character` | Select List | Period → `.`, Comma → `,` |
   | Digit Group Separator | `digit-group-separator` | Select List | Space → один обычный пробел, Comma → `,`, Period → `.`, None ? `none` |
   | Decimal Character Alternative | `decimal-character-alternative` | Text | Символ вводится в Page Designer |
   | Decimal Places | `decimal-places` | Select List | Добавьте значения от `0` до `10` как подписи и возвращаемые значения. |
   | Format Preset | `format-preset` | Select List | Space and comma → `space-comma`, Comma and period → `comma-dot` |
   | Currency | `currency-label` | Text | Укажите символ или код в Page Designer |
   | Currency Position | `currency-position` | Select List | Prefix → `prefix`, Suffix → `suffix` |
   | Minimum Amount | `minimum-amount` | Text | Укажите сумму без группировки в Page Designer |
   | Maximum Amount | `maximum-amount` | Text | Укажите сумму без группировки в Page Designer |
   | Negative Amounts | `negative-amounts` | Select List | Minus sign → `minus`, Parentheses → `parentheses`, Not allowed → `forbid` |

   Оставьте атрибуты необязательными и без значений по умолчанию, как в экспорте.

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
