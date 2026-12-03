# MoneyFormat for Oracle APEX

Oracle APEX **26.2.2**.

[Читать на русском](README.ru.md)

## Install by importing SQL

1. Download [item_type_plugin_moneyformat.sql](item_type_plugin_moneyformat.sql).
2. Open the target application and go to **Shared Components → Plug-ins → Import**.
3. Select the SQL file, choose **Plug-in** if prompted for the file type, and click **Next**.
4. Confirm the target application and complete the import. Check that **MoneyFormat** appears in **Plug-ins**. The export already includes AutoNumeric.

## Use MoneyFormat

1. In **Page Designer**, add a page item and set **Type** to **MoneyFormat**.
2. Set the item name and label, for example `P2_AMOUNT` and **Amount**.
3. Configure the separators.

   | Attribute | What it controls | Example |
   | --- | --- | --- |
   | Decimal Character | Character displayed between the integer and fractional parts. | **Comma** |
   | Digit Group Separator | Character between groups of digits. Leave blank to disable grouping. | **Space** |
   | Decimal Character Alternative | Additional character accepted as a decimal separator when typing. | `.` |
   | Decimal Places | Digits after the decimal separator, from 0 to 10. The default is 2. | **2** |

4. Save and run the page. With these settings, typing `1234.56` displays `1 234,56`. Use a different character for each configured separator. Existing values and read-only fields use the same display settings.

If the item feeds a database `NUMBER` column, check the submitted value in session state. If it contains separators, remove grouping and use an explicit decimal separator when converting it to a number.

## Recreate from source if needed

1. In **Shared Components → Plug-ins → Create → From Scratch**, create an **Item Type** named **MoneyFormat** with static ID `MONEYFORMAT`.
2. Paste [render_item.sql](src/plsql/render_item.sql) into **Source → PL/SQL Code**. Enter `render_item` in **Callbacks → Render Procedure/Function Name**.
3. Under **Supported for**, select **Page Items** only. Select **VARCHAR2** under **Session State → Data Types**. Under **Standard Attributes**, select **Is Visible Widget** first, then **Standard Form Element**, **Session State Changeable**, and **Has Read Only Attribute**. Save the plug-in.
4. Under **Custom Attributes**, create these attributes with **Component** scope.

   | Label | Static ID | Type | Display Value → Return Value |
   | --- | --- | --- | --- |
   | Decimal Character | `decimal-character` | Select List | Period → `.`, Comma → `,` |
   | Digit Group Separator | `digit-group-separator` | Select List | Space → one literal space, Comma → `,`, Period → `.` |
   | Decimal Character Alternative | `decimal-character-alternative` | Text | Enter the character in Page Designer |
   | Decimal Places | `decimal-places` | Select List | Add `0` through `10` as both display and return values. Set the default to `2`. |

   Leave the attributes optional to match the export. The render procedure uses a period when **Decimal Character** is blank.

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
