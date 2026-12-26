CLASS z2ui5_cl_html_editor DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES z2ui5_if_app.
    DATA mv_status TYPE string.
    DATA mv_type TYPE string.
    TYPES: BEGIN OF ty_revision,
             id       TYPE string,
             name     TYPE string,
             language TYPE string,
             source   TYPE string,
           END OF ty_revision.
    DATA mv_name TYPE string.
    DATA mv_language TYPE string.
    DATA mv_source TYPE string.
    DATA mv_values TYPE string.
    DATA mv_html TYPE string.
    DATA mv_ocean TYPE abap_bool.
    DATA mv_link TYPE string.
    DATA mv_action TYPE string.
    DATA mv_logo TYPE string.
    DATA mv_plain TYPE string.
    DATA mv_revision TYPE string.
    DATA mt_versions TYPE STANDARD TABLE OF ty_revision WITH DEFAULT KEY.
    DATA mv_upload TYPE string.
    DATA mv_filename TYPE string.

  PROTECTED SECTION.
    DATA client TYPE REF TO z2ui5_if_client.
    DATA history TYPE STANDARD TABLE OF ty_revision WITH DEFAULT KEY.
    METHODS example.
    METHODS refresh.
    METHODS view_display.
    METHODS download
      IMPORTING
        content  TYPE xstring
        mime     TYPE string
        filename TYPE string.
    METHODS build RETURNING VALUE(result) TYPE REF TO zabapdoc_cl_adoc_textblocks.
    METHODS save.
    METHODS restore IMPORTING append_mode TYPE abap_bool DEFAULT abap_false.
ENDCLASS.

CLASS z2ui5_cl_html_editor IMPLEMENTATION.
  METHOD z2ui5_if_app~main.
    DATA event TYPE string.
    DATA error TYPE REF TO cx_root.
    me->client = client.
    event = client->get_event( ).
    TRY.
        IF client->check_on_init( ) IS NOT INITIAL OR event = `EXAMPLE`.
          example( ).
        ENDIF.
        IF event = `UPLOAD`.
          IF strlen( mv_upload ) > 14000000.
            RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error EXPORTING val = `Choose a file smaller than 10 MB.`.
          ENDIF.
          mv_source = z2ui5_cl_utk_util_context=>conv_get_string_by_xstring( z2ui5_cl_utk_util_context=>conv_get_xstring_by_data_uri( mv_upload ) ).
        ENDIF.
        CASE event.
          WHEN `SAVE`.
            save( ).
          WHEN `RESTORE`.
            restore( ).
          WHEN `INSERT`.
            restore( abap_true ).
          WHEN `TXT`.
            download( content = z2ui5_cl_utk_util_context=>conv_get_xstring_by_string( mv_source )
                      mime = `text/plain` filename = `template.txt` ).
        ENDCASE.
        mv_type = `Success`.
        " Downloads always use the current input, even without a prior preview.
        refresh( ).
        IF event = `HTML`.
          download( content = z2ui5_cl_utk_util_context=>conv_get_xstring_by_string( mv_html )
                    mime = `text/plain` filename = `message.html.txt` ).
        ENDIF.
      CATCH cx_root INTO error.
        mv_type = `Error`.
        mv_status = error->get_text( ).
        CLEAR: mv_plain, mv_html.
    ENDTRY.
    CLEAR: mv_upload, mv_filename.
    view_display( ).
  ENDMETHOD.

  METHOD example.
    CLEAR: mv_ocean, mv_link, mv_logo.
    mv_action = `Open order`.
    mv_name = `Dispatch notice`.
    mv_language = `EN`.
    mv_source = |# Order &ORDER&\nDear &CUSTOMER&,\nYour order is ready for collection.\n- Bring your order number.\n- Meet us at &LOCATION&.|.
    mv_values = |ORDER=4711\nCUSTOMER=Alex Miller\nLOCATION=Dock 4|.
    CLEAR mv_revision.
  ENDMETHOD.

  METHOD refresh.
    DATA text TYPE REF TO zabapdoc_cl_adoc_textblocks.
    DATA temp1 TYPE string.
    DATA theme LIKE temp1.
    DATA header TYPE REF TO zabapdoc_cl_adoc_html.
    DATA footer TYPE REF TO zabapdoc_cl_adoc_html.
    DATA fields TYPE string.
    text = build( ).
    IF mv_ocean = abap_true.
      temp1 = `ocean`.
    ELSE.
      temp1 = `wine`.
    ENDIF.
    theme = temp1.
    header = zabapdoc_cl_adoc_html=>create( theme ).
    header->image( alt = `Logo` cid = mv_logo )->heading( mv_name ).
    footer = zabapdoc_cl_adoc_html=>create( theme ).
    IF mv_link IS NOT INITIAL.
      footer->button( text = mv_action href = mv_link ).
    ENDIF.
    mv_html = header->render( ) && text->to_html( ) && footer->render( ).
    mv_plain = text->to_text( ).
    fields = concat_lines_of( table = text->placeholders( ) sep = `, ` ).
    mv_status = |{ mv_name } / { mv_language } / { lines( text->template( ) ) } paragraphs / Fields { fields }|.
    mt_versions = history.
  ENDMETHOD.

  METHOD download.
    DATA uri TYPE string.
    DATA temp2 TYPE string_table.
    uri = |data:{ mime };base64,{ z2ui5_cl_utk_util_context=>conv_encode_x_base64( content ) }|.
    INSERT uri INTO TABLE temp2.
    INSERT filename INTO TABLE temp2.
    client->follow_up_action( val   = z2ui5_if_client=>cs_event-download_b64_file
                              t_arg = temp2 ).
  ENDMETHOD.

  METHOD build.
    DATA rows TYPE string_table.
    DATA row LIKE LINE OF rows.
    DATA style TYPE string.
    DATA pair LIKE LINE OF rows.
    DATA pos TYPE i.
    IF mv_source IS INITIAL OR mv_name IS INITIAL OR mv_language IS INITIAL OR strlen( mv_source ) > 50000.
      RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error EXPORTING val = `Enter a name, language and 1 to 50000 characters of text.`.
    ENDIF.
    result = zabapdoc_cl_adoc_textblocks=>create( ).
    SPLIT mv_source AT |\n| INTO TABLE rows.
    LOOP AT rows INTO row.
      row = replace( val = row sub = |\r| with = `` occ = 0 ).
      style = `P`.
      IF strlen( row ) >= 2.
        CASE row(2).
          WHEN `# `.
            style = `H1`.
          WHEN `- `.
            style = `LI`.
          WHEN `* `.
            style = `B`.
          WHEN `/ `.
            style = `I`.
          WHEN `_ `.
            style = `U`.
        ENDCASE.
        IF style <> `P`.
          row = substring( val = row off = 2 ).
        ENDIF.
      ENDIF.
      result->add( text = row style = style ).
    ENDLOOP.
    SPLIT mv_values AT |\n| INTO TABLE rows.
    LOOP AT rows INTO pair WHERE table_line IS NOT INITIAL.
      pos = find( val = pair sub = `=` ).
      IF pos < 1.
        RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error EXPORTING val = `Enter one NAME=value per line.`.
      ENDIF.
      result->set( name  = condense( substring( val = pair len = pos ) )
                   value = substring( val = pair off = pos + 1 ) ).
    ENDLOOP.
  ENDMETHOD.

  METHOD save.
    DATA temp4 TYPE ty_revision.
    IF lines( history ) >= 50 OR strlen( mv_source ) > 50000 OR mv_source IS INITIAL OR mv_name IS INITIAL OR mv_language IS INITIAL.
      RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error EXPORTING val = `Enter a name, language and template. Limit: 50 versions per session.`.
    ENDIF.
    mv_revision = |{ lines( history ) + 1 }|.
    temp4-id = mv_revision.
    temp4-name = mv_name.
    temp4-language = mv_language.
    temp4-source = mv_source.
    INSERT temp4 INTO TABLE history.
    mt_versions = history.
  ENDMETHOD.

  METHOD restore.
    DATA entry TYPE ty_revision.
    READ TABLE history INTO entry WITH KEY id = mv_revision.
    IF sy-subrc <> 0.
      RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error EXPORTING val = `Enter an existing version number.`.
    ENDIF.
    IF append_mode = abap_true.
      mv_source = mv_source && |\n| && entry-source.
    ELSE.
      mv_name = entry-name.
      mv_language = entry-language.
      mv_source = entry-source.
    ENDIF.
  ENDMETHOD.

  METHOD view_display.
    DATA view TYPE REF TO z2ui5_cl_ui5_view_builder.
    DATA page TYPE REF TO z2ui5_cl_ui5_view_builder.
    DATA node TYPE REF TO z2ui5_cl_ui5_view_builder.
    DATA bar TYPE REF TO z2ui5_cl_ui5_view_builder.
    DATA body TYPE REF TO z2ui5_cl_ui5_view_builder.
    DATA grid TYPE REF TO z2ui5_cl_ui5_view_builder.
    DATA left TYPE REF TO z2ui5_cl_ui5_view_builder.
    DATA right TYPE REF TO z2ui5_cl_ui5_view_builder.
    DATA list TYPE REF TO z2ui5_cl_ui5_view_builder.
    DATA cell TYPE REF TO z2ui5_cl_ui5_view_builder.
    view = z2ui5_cl_ui5_view_builder=>factory( )->ele( n = `View` ns = `mvc`
        )->a( n = `xmlns` v = `sap.m`
        )->a( n = `xmlns:mvc` v = `sap.ui.core.mvc`
        )->a( n = `xmlns:l` v = `sap.ui.layout`
        )->a( n = `xmlns:z2ui5` v = `z2ui5.cc`
        )->a( n = `displayBlock` v = `true`
        )->a( n = `height` v = `100%` ).
    page = view->ele( `Page`
        )->a( n = `title` v = `HTML Editor`
        )->a( n = `showNavButton` b = client->check_app_prev_stack( )
        )->a( n = `navButtonPress` v = client->_event_nav_app_leave( ) ).
    node = page->ele( `subHeader` ).
    bar = node->ele( `OverflowToolbar` ).
    bar->tag( `Button`
        )->a( n = `text` v = `Example`
        )->a( n = `press` v = client->_event( `EXAMPLE` )
        )->a( n = `icon` v = `sap-icon://education` ).
    bar->tag( n = `FileUploader` ns = `z2ui5`
        )->a( n = `value` v = client->_bind( mv_upload )
        )->a( n = `path` v = client->_bind( mv_filename )
        )->a( n = `buttonText` v = `Open TXT`
        )->a( n = `buttonOnly` v = `true`
        )->a( n = `fileType` v = `txt`
        )->a( n = `checkDirectUpload` v = `true`
        )->a( n = `upload` v = client->_event( `UPLOAD` ) ).
    bar->tag( `Button`
        )->a( n = `text` v = `Save version`
        )->a( n = `press` v = client->_event( `SAVE` )
        )->a( n = `icon` v = `sap-icon://save` ).
    bar->tag( `Button`
        )->a( n = `text` v = `TXT`
        )->a( n = `press` v = client->_event( `TXT` )
        )->a( n = `icon` v = `sap-icon://download` ).
    bar->tag( `Button`
        )->a( n = `text` v = `HTML source`
        )->a( n = `press` v = client->_event( `HTML` )
        )->a( n = `icon` v = `sap-icon://download` ).
    bar->tag( `ToolbarSpacer` ).
    bar->tag( `Button`
        )->a( n = `text` v = `Preview`
        )->a( n = `press` v = client->_event( `RUN` )
        )->a( n = `icon` v = `sap-icon://refresh`
        )->a( n = `type` v = `Emphasized` ).
    bar->tag( `Link` )->a( n = `text` v = `Studio` )->a( n = `href` v = `https://abap-documents.github.io/app-document-studio/` )->a( n = `target` v = `_blank` ).
    bar->tag( `Link` )->a( n = `text` v = `Docs` )->a( n = `href` v = `https://abap-documents.github.io/docs/` )->a( n = `target` v = `_blank` ).
    body = page->ele( `VBox`
        )->a( n = `class` v = `sapUiResponsiveContentPadding` ).
    body->tag( `MessageStrip`
        )->a( n = `text` v = client->_bind( mv_status )
        )->a( n = `type` v = client->_bind( mv_type )
        )->a( n = `showIcon` v = `true`
        )->a( n = `class` v = `sapUiSmallMarginBottom` ).
    grid = body->ele( n = `Grid` ns = `l`
        )->a( n = `defaultSpan` v = `XL6 L6 M12 S12`
        )->a( n = `hSpacing` v = `1`
        )->a( n = `vSpacing` v = `1`
        )->a( n = `containerQuery` v = `true` ).
    left = grid->ele( `Panel`
        )->a( n = `headerText` v = `Template` ).
    right = grid->ele( `Panel`
        )->a( n = `headerText` v = `Formatted preview` ).
    left->tag( `Label`
        )->a( n = `text` v = `Report or email title`
        )->a( n = `width` v = `100%`
        )->a( n = `class` v = `sapUiSmallMarginTop` ).
    left->tag( `Input`
        )->a( n = `value` v = client->_bind( mv_name ) ).
    left->tag( `Label`
        )->a( n = `text` v = `Language key`
        )->a( n = `width` v = `100%`
        )->a( n = `class` v = `sapUiSmallMarginTop` ).
    left->tag( `Input`
        )->a( n = `value` v = client->_bind( mv_language )
        )->a( n = `maxLength` v = `5` ).
    left->tag( `Label`
        )->a( n = `text` v = `One paragraph per line`
        )->a( n = `width` v = `100%`
        )->a( n = `class` v = `sapUiSmallMarginTop` ).
    left->tag( `TextArea`
        )->a( n = `value` v = client->_bind( mv_source )
        )->a( n = `change` v = client->_event( `PREVIEW` )
        )->a( n = `width` v = `100%`
        )->a( n = `rows` v = `10` ).
    left->tag( `Text`
        )->a( n = `text` v = `Prefix a line with # for a heading, - for a list, * for bold, / for italic or _ for underline. Use a space after the prefix.` ).
    left->tag( `Label`
        )->a( n = `text` v = `Values (one NAME=value per line)`
        )->a( n = `width` v = `100%`
        )->a( n = `class` v = `sapUiSmallMarginTop` ).
    left->tag( `TextArea`
        )->a( n = `value` v = client->_bind( mv_values )
        )->a( n = `change` v = client->_event( `PREVIEW` )
        )->a( n = `width` v = `100%`
        )->a( n = `rows` v = `5` ).
    left->tag( `CheckBox` )->a( n = `text` v = `Ocean theme` )->a( n = `selected` v = client->_bind( mv_ocean ) ).
    left->tag( `Input` )->a( n = `value` v = client->_bind( mv_logo ) )->a( n = `placeholder` v = `Optional logo content ID` ).
    left->tag( `Input` )->a( n = `value` v = client->_bind( mv_action ) )->a( n = `placeholder` v = `Button caption` ).
    left->tag( `Input` )->a( n = `value` v = client->_bind( mv_link ) )->a( n = `placeholder` v = `Approved HTTPS destination` ).
    right->tag( `FormattedText`
        )->a( n = `htmlText` v = client->_bind( mv_html )
        )->a( n = `class` v = `sapUiSmallMarginBottom` ).
    right->tag( `Label`
        )->a( n = `text` v = `Plain text`
        )->a( n = `width` v = `100%`
        )->a( n = `class` v = `sapUiSmallMarginTop` ).
    right->tag( `TextArea`
        )->a( n = `value` v = client->_bind( mv_plain )
        )->a( n = `width` v = `100%`
        )->a( n = `rows` v = `7`
        )->a( n = `editable` v = `false` ).
    right->tag( `Label`
        )->a( n = `text` v = `HTML fragment`
        )->a( n = `width` v = `100%`
        )->a( n = `class` v = `sapUiSmallMarginTop` ).
    right->tag( `TextArea`
        )->a( n = `value` v = client->_bind( mv_html )
        )->a( n = `width` v = `100%`
        )->a( n = `rows` v = `6`
        )->a( n = `editable` v = `false` ).
    left = body->ele( `Panel`
        )->a( n = `headerText` v = `Versions in this session` ).
    left->tag( `Label`
        )->a( n = `text` v = `Version number`
        )->a( n = `width` v = `100%`
        )->a( n = `class` v = `sapUiSmallMarginTop` ).
    left->tag( `Input`
        )->a( n = `value` v = client->_bind( mv_revision ) ).
    left->tag( `Button`
        )->a( n = `text` v = `Restore`
        )->a( n = `press` v = client->_event( `RESTORE` ) ).
    left->tag( `Button`
        )->a( n = `text` v = `Append to current text`
        )->a( n = `press` v = client->_event( `INSERT` ) ).
    list = left->ele( `Table`
        )->a( n = `items` v = client->_bind( mt_versions )
        )->a( n = `noDataText` v = `No entries`
        )->a( n = `growing` v = `true`
        )->a( n = `growingThreshold` v = `30` ).
    node = list->ele( `columns` ).
    cell = node->ele( `Column` ).
    cell->tag( `Text`
        )->a( n = `text` v = `Version` ).
    cell = node->ele( `Column`
        )->a( n = `minScreenWidth` v = `Tablet`
        )->a( n = `demandPopin` v = `true` ).
    cell->tag( `Text`
        )->a( n = `text` v = `Block` ).
    cell = node->ele( `Column`
        )->a( n = `minScreenWidth` v = `Tablet`
        )->a( n = `demandPopin` v = `true` ).
    cell->tag( `Text`
        )->a( n = `text` v = `Language` ).
    node = list->ele( `items` ).
    cell = node->ele( `ColumnListItem` ).
    node = cell->ele( `cells` ).
    node->tag( `Text`
        )->a( n = `text` v = `{ID}` ).
    node->tag( `Text`
        )->a( n = `text` v = `{NAME}` ).
    node->tag( `Text`
        )->a( n = `text` v = `{LANGUAGE}` ).

    client->view_display( view->stringify( ) ).
  ENDMETHOD.
ENDCLASS.
