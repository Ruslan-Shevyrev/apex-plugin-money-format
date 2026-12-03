e_numeric_overflow exception;
pragma exception_init(e_numeric_overflow, -1426);

type t_moneyformat_settings is record (
    decimal_character varchar2(32767),
    group_separator   varchar2(32767),
    alternative       varchar2(32767),
    decimal_places    varchar2(32767),
    currency_label    varchar2(32767),
    currency_position varchar2(32767),
    negative_amounts  varchar2(32767),
    minimum_text      varchar2(32767),
    maximum_text      varchar2(32767),
    minimum_value     number,
    maximum_value     number,
    error_message     varchar2(4000)
);

function decimal_number(p_value in varchar2) return number is
    l_digits varchar2(32767) := ltrim(p_value, '+-');
    l_sign   pls_integer := case when substr(p_value, 1, 1) = '-' then -1 else 1 end;
    l_point  pls_integer := instr(l_digits, '.');
    l_fraction varchar2(32767);
begin
    if not regexp_like(p_value, '^[+-]?([0-9]+(\.[0-9]+)?|\.[0-9]+)$') then
        raise value_error;
    end if;

    if l_point = 0 then
        return l_sign * to_number(l_digits);
    end if;
    l_fraction := substr(l_digits, l_point + 1);
    return l_sign * (nvl(to_number(substr(l_digits, 1, l_point - 1)), 0) +
        to_number(l_fraction) / power(10, length(l_fraction)));
end decimal_number;

function moneyformat_settings(p_item in apex_plugin.t_item) return t_moneyformat_settings is
    l_settings t_moneyformat_settings;
    l_preset constant varchar2(32767) := p_item.attributes.get_varchar2('format-preset');
begin
    l_settings.decimal_character := coalesce(
        p_item.attributes.get_varchar2('decimal-character'),
        case when l_preset = 'space-comma' then ',' else '.' end
    );
    l_settings.group_separator := coalesce(
        p_item.attributes.get_varchar2('digit-group-separator'),
        case l_preset when 'space-comma' then ' ' when 'comma-dot' then ',' end
    );
    if l_settings.group_separator = 'none' then
        l_settings.group_separator := null;
    end if;

    l_settings.alternative := p_item.attributes.get_varchar2('decimal-character-alternative');
    l_settings.decimal_places := p_item.attributes.get_varchar2('decimal-places');
    l_settings.currency_label := trim(p_item.attributes.get_varchar2('currency-label'));
    l_settings.currency_position := nvl(p_item.attributes.get_varchar2('currency-position'), 'suffix');
    l_settings.negative_amounts := p_item.attributes.get_varchar2('negative-amounts');
    l_settings.minimum_text := trim(p_item.attributes.get_varchar2('minimum-amount'));
    l_settings.maximum_text := trim(p_item.attributes.get_varchar2('maximum-amount'));

    if l_settings.group_separator = l_settings.decimal_character then
        l_settings.error_message := 'Decimal Character and Digit Group Separator must be different.';
    elsif l_settings.group_separator = l_settings.alternative then
        l_settings.error_message := 'Decimal Character Alternative and Digit Group Separator must be different.';
    elsif l_settings.alternative = l_settings.decimal_character then
        l_settings.error_message := 'Decimal Character Alternative and Decimal Character must be different.';
    elsif l_settings.decimal_places is not null and not regexp_like(l_settings.decimal_places, '^([0-9]|10)$') then
        l_settings.error_message := 'Decimal Places must be a whole number from 0 to 10.';
    elsif length(l_settings.currency_label) > 20 or regexp_like(l_settings.currency_label, '[0-9.,()+-]') or
        instr(l_settings.currency_label, unistr('\2212')) > 0 then
        l_settings.error_message := 'Currency must be a symbol or code of up to 20 characters without digits, signs or separators.';
    else
        if l_settings.minimum_text is not null then
            l_settings.minimum_value := decimal_number(l_settings.minimum_text);
        end if;
        if l_settings.maximum_text is not null then
            l_settings.maximum_value := decimal_number(l_settings.maximum_text);
        end if;
        if l_settings.minimum_value > l_settings.maximum_value then
            l_settings.error_message := 'Minimum Amount must not exceed Maximum Amount.';
        elsif l_settings.negative_amounts = 'forbid' and l_settings.maximum_value < 0 then
            l_settings.error_message := 'Maximum Amount must not be negative when negative amounts are prohibited.';
        end if;
    end if;
    return l_settings;
exception
    when value_error or invalid_number or e_numeric_overflow then
        l_settings.error_message := 'Enter limits without grouping and use a period for decimals, for example 1000.50.';
        return l_settings;
end moneyformat_settings;

procedure validate_item(
    p_item   in            apex_plugin.t_item,
    p_plugin in            apex_plugin.t_plugin,
    p_param  in            apex_plugin.t_item_validation_param,
    p_result in out nocopy apex_plugin.t_item_validation_result
) is
    l_settings constant t_moneyformat_settings := moneyformat_settings(p_item);
    l_value    varchar2(32767) := trim(replace(p_param.value, unistr('\2212'), '-'));
    l_negative boolean := false;
    l_number   number;
    l_decimal  pls_integer;
begin
    p_result.display_location := apex_plugin.c_inline_with_field_and_notif;
    p_result.page_item_name := p_item.name;

    if l_settings.error_message is not null then
        p_result.message := l_settings.error_message;
        return;
    end if;
    if l_value is null or (l_settings.minimum_text is null and l_settings.maximum_text is null
        and nvl(l_settings.negative_amounts, 'minus') <> 'forbid' and l_settings.decimal_places is null) then
        return;
    end if;

    if substr(l_value, 1, 1) = '(' and substr(l_value, -1) = ')' then
        l_negative := true;
        l_value := trim(substr(l_value, 2, length(l_value) - 2));
    elsif substr(l_value, 1, 1) = '-' then
        l_negative := true;
        l_value := ltrim(substr(l_value, 2));
    end if;

    if l_settings.currency_label is not null then
        if l_settings.currency_position = 'prefix' and
            substr(l_value, 1, length(l_settings.currency_label)) = l_settings.currency_label then
            l_value := ltrim(substr(l_value, length(l_settings.currency_label) + 1));
        elsif l_settings.currency_position = 'suffix' and
            substr(l_value, -length(l_settings.currency_label)) = l_settings.currency_label then
            l_value := rtrim(substr(l_value, 1, length(l_value) - length(l_settings.currency_label)));
        end if;
    end if;

    if not l_negative and substr(l_value, 1, 1) = '-' then
        l_negative := true;
        l_value := ltrim(substr(l_value, 2));
    end if;

    l_decimal := instr(l_value, l_settings.decimal_character);
    if l_settings.group_separator is not null then
        if l_decimal > 0 then
            l_value := replace(substr(l_value, 1, l_decimal - 1), l_settings.group_separator) ||
                substr(l_value, l_decimal);
        else
            l_value := replace(l_value, l_settings.group_separator);
        end if;
    end if;
    l_value := replace(l_value, l_settings.decimal_character, '.');

    if l_value is null or not regexp_like(l_value, '^([0-9]+(\.[0-9]+)?|\.[0-9]+)$') then
        raise value_error;
    end if;
    l_number := decimal_number(case when l_negative then '-' end || l_value);

    if l_number < 0 and l_settings.negative_amounts = 'forbid' then
        p_result.message := 'Negative amounts are not allowed.';
    elsif l_number < l_settings.minimum_value then
        p_result.message := 'Amount must be at least ' || l_settings.minimum_text || '.';
    elsif l_number > l_settings.maximum_value then
        p_result.message := 'Amount must be no greater than ' || l_settings.maximum_text || '.';
    elsif l_settings.decimal_places is not null and instr(l_value, '.') > 0
        and length(substr(l_value, instr(l_value, '.') + 1)) > to_number(l_settings.decimal_places) then
        p_result.message := 'Amount may have up to ' || l_settings.decimal_places || ' decimal places.';
    end if;
exception
    when value_error or invalid_number or e_numeric_overflow then
        p_result.message := 'Enter a valid amount.';
end validate_item;

procedure render_item(
    p_item   in            apex_plugin.t_item,
    p_plugin in            apex_plugin.t_plugin,
    p_param  in            apex_plugin.t_item_render_param,
    p_result in out nocopy apex_plugin.t_item_render_result
) is
    l_settings constant t_moneyformat_settings := moneyformat_settings(p_item);
    l_display_only constant boolean := p_param.is_printer_friendly or p_param.is_readonly;
    l_id_attribute constant varchar2(32767) := ' id="' || apex_escape.html_attribute(p_item.name) || '"';
    l_options varchar2(32767);
begin
    if l_settings.error_message is not null then
        sys.htp.prn('<span' || l_id_attribute || ' role="alert">' ||
            apex_escape.html('MoneyFormat (' || p_item.name || '): ' || l_settings.error_message) || '</span>');
        return;
    end if;

    if l_display_only then
        sys.htp.prn('<span' || l_id_attribute || '>' || apex_escape.html(p_param.value) || '</span>');
    else
        sys.htp.prn(
            '<input type="text" inputmode="decimal"' || l_id_attribute ||
            ' name="' || apex_escape.html_attribute(apex_plugin.get_input_name_for_item) || '"' ||
            ' class="' || apex_escape.html_attribute('apex-item-text text_field ' || p_item.element_css_classes) || '"' ||
            ' value="' || apex_escape.html_attribute(p_param.value) || '">'
        );
        p_result.is_navigable := true;
    end if;

    l_options := 'decimalCharacter: ' || apex_escape.js_literal(l_settings.decimal_character) ||
        ', digitGroupSeparator: ' || nvl(apex_escape.js_literal(l_settings.group_separator), q'['']') ||
        ', overrideMinMaxLimits: "ignore"' ||
        case when l_settings.decimal_places is null then ', decimalPlaces: 38, allowDecimalPadding: false'
             else ', decimalPlaces: ' || l_settings.decimal_places end;

    if l_settings.alternative is not null then
        l_options := l_options || ', decimalCharacterAlternative: ' || apex_escape.js_literal(l_settings.alternative);
    end if;

    if l_settings.currency_label is not null then
        if l_settings.currency_position = 'prefix' then
            l_options := l_options || ', currencySymbolPlacement: "p", currencySymbol: ' ||
                apex_escape.js_literal(l_settings.currency_label);
        else
            l_options := l_options || ', currencySymbolPlacement: "s", currencySymbol: ' ||
                apex_escape.js_literal(' ' || l_settings.currency_label);
        end if;
    end if;

    if l_settings.negative_amounts = 'parentheses' then
        l_options := l_options || ', negativeBracketsTypeOnBlur: "(,)"';
    elsif l_settings.negative_amounts = 'minus' then
        l_options := l_options || ', negativeSignCharacter: ' || apex_escape.js_literal(unistr('\2212'));
    end if;

    apex_javascript.add_library(
        p_name      => 'autonumeric.min',
        p_directory => p_plugin.file_prefix,
        p_version   => null
    );

    apex_javascript.add_onload_code(
        '(function (element, options) {' ||
        q'~
            const editable = element.tagName === "INPUT";
            let value = editable ? element.value : element.textContent;

            if (value.trim() !== "") {
                // A grouped integer can be returned without a decimal marker when padding is off.
                if ((options.decimalPlaces === 0 || options.allowDecimalPadding === false) &&
                    options.digitGroupSeparator === "." && /^-?[0-9]{1,3}(\.[0-9]{3})+$/.test(value)) {
                    value = value.replace(/\./g, "");
                }

                try {
                    value = AutoNumeric.format(value, options);
                } catch (error) {
                    // Keep an unrecognized value visible so it can be corrected.
                    return;
                }

                if (editable) {
                    element.value = value;
                } else {
                    element.textContent = value;
                }
            }

            if (editable) {
                new AutoNumeric(element, options);
            }
        ~' ||
        '})(document.getElementById(' || apex_escape.js_literal(p_item.name) ||
        '), {' || l_options || '});'
    );
end render_item;
