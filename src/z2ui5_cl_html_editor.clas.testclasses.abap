CLASS ltcl_app DEFINITION DEFERRED.
CLASS z2ui5_cl_html_editor DEFINITION LOCAL FRIENDS ltcl_app.

CLASS ltcl_app DEFINITION FINAL FOR TESTING DURATION SHORT RISK LEVEL HARMLESS.
  PRIVATE SECTION.
    METHODS example FOR TESTING.
    METHODS outputs FOR TESTING.
    METHODS invalid_input FOR TESTING.
    METHODS unknown_version FOR TESTING.
ENDCLASS.

CLASS ltcl_app IMPLEMENTATION.
  METHOD example.
    DATA app TYPE REF TO z2ui5_cl_html_editor.
    CREATE OBJECT app TYPE z2ui5_cl_html_editor.
    app->example( ).
    app->mv_type = `Success`.
    app->refresh( ).
    cl_abap_unit_assert=>assert_not_initial( app->mv_status ).
    cl_abap_unit_assert=>assert_char_cp( act = app->mv_html exp = `*<h1>Order 4711</h1>*<ul>*` ).
    app->save( ).
    app->mv_language = `EN-US`.
    app->mv_source = `# Purchase order &ORDER&`.
    app->save( ).
    app->mv_revision = `1`.
    app->restore( ).
    cl_abap_unit_assert=>assert_equals( act = app->mv_language exp = `EN` ).
    cl_abap_unit_assert=>assert_equals( act = lines( app->history ) exp = 2 ).
  ENDMETHOD.

  METHOD outputs.
    DATA app TYPE REF TO z2ui5_cl_html_editor.
    CREATE OBJECT app TYPE z2ui5_cl_html_editor.
    app->example( ).
    app->mv_values = |ORDER=1\nCUSTOMER=A & B\nLOCATION=Here|.
    app->refresh( ).
    cl_abap_unit_assert=>assert_char_cp( act = app->mv_html exp = `*Dispatch notice*A &amp; B*` ).
  ENDMETHOD.

  METHOD invalid_input.
    DATA app TYPE REF TO z2ui5_cl_html_editor.
    DATA error TYPE REF TO z2ui5_cx_utk_util_error.
    CREATE OBJECT app TYPE z2ui5_cl_html_editor.
    app->example( ).
    app->mv_values = `ORDER 4711`.
    TRY.
        app->refresh( ).
        cl_abap_unit_assert=>fail( `A value line without = is accepted` ).
      CATCH z2ui5_cx_utk_util_error INTO error.
        cl_abap_unit_assert=>assert_char_cp( act = error->get_text( ) exp = `*NAME=value*` ).
    ENDTRY.
    app->example( ).
    CLEAR app->mv_language.
    TRY.
        app->refresh( ).
        cl_abap_unit_assert=>fail( `A template without a language is accepted` ).
      CATCH z2ui5_cx_utk_util_error INTO error.
        cl_abap_unit_assert=>assert_char_cp( act = error->get_text( ) exp = `*language*` ).
    ENDTRY.
  ENDMETHOD.

  METHOD unknown_version.
    DATA app TYPE REF TO z2ui5_cl_html_editor.
    DATA error TYPE REF TO z2ui5_cx_utk_util_error.
    CREATE OBJECT app TYPE z2ui5_cl_html_editor.
    app->example( ).
    app->save( ).
    app->mv_revision = `2`.
    TRY.
        app->restore( ).
        cl_abap_unit_assert=>fail( `A version that was never saved is restored` ).
      CATCH z2ui5_cx_utk_util_error INTO error.
        cl_abap_unit_assert=>assert_char_cp( act = error->get_text( ) exp = `*version number*` ).
    ENDTRY.
  ENDMETHOD.
ENDCLASS.
