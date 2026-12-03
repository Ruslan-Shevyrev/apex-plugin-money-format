procedure render_item(
    p_item   in            apex_plugin.t_item,
    p_plugin in            apex_plugin.t_plugin,
    p_param  in            apex_plugin.t_item_render_param,
    p_result in out nocopy apex_plugin.t_item_render_result
) is
    l_decimal      constant varchar2(32767) := nvl(p_item.attributes.get_varchar2('decimal-character'), '.');
    l_group        constant varchar2(32767) := p_item.attributes.get_varchar2('digit-group-separator');
    l_alternative  constant varchar2(32767) := p_item.attributes.get_varchar2('decimal-character-alternative');
    l_places       constant varchar2(32767) := nvl(p_item.attributes.get_varchar2('decimal-places'), '2');
    l_display_only constant boolean := p_param.is_printer_friendly or p_param.is_readonly;
    l_id_attribute constant varchar2(32767) := ' id="' || apex_escape.html_attribute(p_item.name) || '"';
    l_error   varchar2(4000);
    l_options varchar2(32767);
begin
    if l_group = l_decimal then
        l_error := 'Decimal Character and Digit Group Separator must be different.';
    elsif l_group = l_alternative then
        l_error := 'Decimal Character Alternative and Digit Group Separator must be different.';
    elsif l_alternative = l_decimal then
        l_error := 'Decimal Character Alternative and Decimal Character must be different.';
    elsif not regexp_like(l_places, '^([0-9]|10)$') then
        l_error := 'Decimal Places must be a whole number from 0 to 10.';
    end if;

    if l_error is not null then
        sys.htp.prn('<span' || l_id_attribute || ' role="alert">' ||
            apex_escape.html('MoneyFormat (' || p_item.name || '): ' || l_error) || '</span>');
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

    l_options := 'decimalCharacter: ' || apex_escape.js_literal(l_decimal) ||
        ', digitGroupSeparator: ' || nvl(apex_escape.js_literal(l_group), q'['']') ||
        ', decimalPlaces: ' || l_places;

    if l_alternative is not null then
        l_options := l_options || ', decimalCharacterAlternative: ' || apex_escape.js_literal(l_alternative);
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
                // At zero places, a dot followed by a full group can be a submitted thousands separator.
                if (options.decimalPlaces === 0 && options.digitGroupSeparator === "." &&
                    /^-?[0-9]{1,3}(\.[0-9]{3})+$/.test(value)) {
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
