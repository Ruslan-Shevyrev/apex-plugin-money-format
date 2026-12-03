# MoneyFormat for Oracle APEX

Oracle APEX **26.2.2**.

[Читать на русском](README.ru.md)

![Local MoneyFormat demo showing RUB, USD, a EUR refund, and a four-decimal unit price](docs/images/moneyformat-demo.png)

## Install by importing SQL

1. Download [item_type_plugin_moneyformat.sql](item_type_plugin_moneyformat.sql).
2. Open the target application and go to **Shared Components → Plug-ins → Import**.
3. Select the SQL file, choose **Plug-in** if prompted for the file type, and click **Next**.
4. Confirm the target application and complete the import. Check that **MoneyFormat** appears in **Plug-ins**. The export already includes AutoNumeric.

## Use MoneyFormat

1. In **Page Designer**, add a page item and set **Type** to **MoneyFormat**.
2. Set the item name and label, for example `P2_AMOUNT` and **Amount**.
3. Configure the fields you need.

   | Attribute | Behavior |
   | --- | --- |
   | Format Preset | Choose **Space and comma** (`1 234,56`) or **Comma and period** (`1,234.56`). Explicit separator settings override the preset. |
   | Decimal Character | Decimal separator. A blank value uses the preset or a period. |
   | Digit Group Separator | Grouping separator. A blank value uses the preset, if selected. Choose **None** to disable grouping even with a preset. |
   | Decimal Character Alternative | Optional character accepted as a decimal separator during typing. Use a different character for each configured separator. |
   | Decimal Places | Set from 0 to 10 to round and pad the amount. Leave blank to preserve the entered precision without padding, up to 38 fractional digits. |
   | Currency / Currency Position | Enter a symbol or code and choose **Prefix** or **Suffix**, for example `$1,234.56` or `1 234,56 EUR`. Blank currency displays the amount alone. The default position is **Suffix**. |
   | Minimum Amount / Maximum Amount | Optional inclusive bounds checked on page submission. Enter values without thousands separators and use a period for fractions, for example `1000000.50`. Leave either bound blank to omit that check. |
   | Negative Amounts | Leave blank to allow negatives with the standard minus sign. Choose **Minus sign** for `−1 234,56`, **Parentheses** for `(1 234,56)` when unfocused, or **Not allowed** to reject negative values on submission. |

4. Save and run the page. For example, select **Space and comma**, set **Decimal Places** to **2**, and enter `EUR` in **Currency**. Typing `1234,56` displays `1 234,56 EUR`.

The item submits the displayed text. When saving it to an Oracle `NUMBER` column, strip the configured currency and grouping, account for negative parentheses if enabled, and convert with the configured decimal separator. Run validations on the submit request. If you save through a custom AJAX process, apply the same bounds and negative-value checks there.

## Recreate from source if needed

1. In **Shared Components → Plug-ins → Create → From Scratch**, create an **Item Type** named **MoneyFormat** with static ID `MONEYFORMAT`.
2. Paste [render_item.sql](src/plsql/render_item.sql) into **Source → PL/SQL Code**. Enter `render_item` in **Callbacks → Render Procedure/Function Name** and `validate_item` in **Validation Procedure Name**.
3. Under **Supported for**, select **Page Items** only. Select **VARCHAR2** under **Session State → Data Types**. Under **Standard Attributes**, select **Is Visible Widget** first, then **Standard Form Element**, **Session State Changeable**, and **Has Read Only Attribute**. Save the plug-in.
4. Under **Custom Attributes**, create these attributes with **Component** scope.

   | Label | Static ID | Type | Display Value → Return Value |
   | --- | --- | --- | --- |
   | Decimal Character | `decimal-character` | Select List | Period → `.`, Comma → `,` |
   | Digit Group Separator | `digit-group-separator` | Select List | Space → one literal space, Comma → `,`, Period → `.`, None ? `none` |
   | Decimal Character Alternative | `decimal-character-alternative` | Text | Enter the character in Page Designer |
   | Decimal Places | `decimal-places` | Select List | Add `0` through `10` as both display and return values. |
   | Format Preset | `format-preset` | Select List | Space and comma → `space-comma`, Comma and period → `comma-dot` |
   | Currency | `currency-label` | Text | Enter a symbol or code in Page Designer |
   | Currency Position | `currency-position` | Select List | Prefix → `prefix`, Suffix → `suffix` |
   | Minimum Amount | `minimum-amount` | Text | Enter an ungrouped amount in Page Designer |
   | Maximum Amount | `maximum-amount` | Text | Enter an ungrouped amount in Page Designer |
   | Negative Amounts | `negative-amounts` | Select List | Minus sign → `minus`, Parentheses → `parentheses`, Not allowed → `forbid` |

   Leave the attributes optional and their defaults blank to match the export.

5. Under **Files → Create File**, upload [autonumeric.min.js](src/js/autonumeric.min.js) and leave **Directory** blank.
6. Test the item on a page, including submission. Use **Export Plug-in** to generate a new SQL installer.

## AutoNumeric license

[AutoNumeric](https://github.com/autoNumeric/autoNumeric) 4.6.0 is distributed under the MIT License. The full copyright and permission notice is included in [autonumeric.min.js](src/js/autonumeric.min.js) and in the JavaScript embedded in the installer.

<table>
	<tr>
		<td valign="center" width="49%"><img src="https://github.com/Ruslan-Shevyrev/Ruslan-Shevyrev/blob/main/logoRS/logo_mini.gif" title="logo"></td>
		<td valign="center" width="49%"><img src="https://github.com/Ruslan-Shevyrev/Ruslan-Shevyrev/blob/main/logoRS/logoRS_FULL.png" title="RuslanShevyrev"></td>
	</tr>
</table>
