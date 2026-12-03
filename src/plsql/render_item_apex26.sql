procedure render_item(
    p_item   in            apex_plugin.t_item,
    p_plugin in            apex_plugin.t_plugin,
    p_param  in            apex_plugin.t_item_render_param,
    p_result in out nocopy apex_plugin.t_item_render_result
) is
    l_decimal     constant varchar2(32767) := nvl(p_item.attributes.get_varchar2('decimal-character'), '.');
    l_group       constant varchar2(32767) := p_item.attributes.get_varchar2('digit-group-separator');
    l_alternative constant varchar2(32767) := p_item.attributes.get_varchar2('decimal-character-alternative');
    l_options varchar2(32767);
begin
    if p_param.is_printer_friendly or p_param.is_readonly then
        sys.htp.prn(apex_escape.html(p_param.value));
        return;
    end if;

    sys.htp.prn(
        '<input type="text" inputmode="decimal"' ||
        ' id="' || apex_escape.html_attribute(p_item.name) || '"' ||
        ' name="' || apex_escape.html_attribute(apex_plugin.get_input_name_for_item) || '"' ||
        ' class="' || apex_escape.html_attribute('apex-item-text text_field ' || p_item.element_css_classes) || '"' ||
        ' value="' || apex_escape.html_attribute(p_param.value) || '">'
    );

    l_options := 'decimalCharacter: ' || apex_escape.js_literal(l_decimal) ||
        ', digitGroupSeparator: ' || nvl(apex_escape.js_literal(l_group), q'['']');

    if l_alternative is not null then
        l_options := l_options || ', decimalCharacterAlternative: ' || apex_escape.js_literal(l_alternative);
    end if;

    apex_javascript.add_library(
        p_name      => 'autonumeric.min',
        p_directory => p_plugin.file_prefix,
        p_version   => null
    );

    apex_javascript.add_onload_code(
        'new AutoNumeric(document.getElementById(' || apex_escape.js_literal(p_item.name) ||
        '), {' || l_options || '});'
    );

    p_result.is_navigable := true;
end render_item;
