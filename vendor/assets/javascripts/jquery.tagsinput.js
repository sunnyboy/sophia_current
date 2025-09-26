/*
  jQuery Tags Input Plugin 1.3.3

  Copyright (c) 2011 XOXCO, Inc

  Documentation for this plugin lives here:
  http://xoxco.com/clickable/jquery-tags-input

  Licensed under the MIT license:
  http://www.opensource.org/licenses/mit-license.php

  ben@xoxco.com

*/

// Yuri Leikind's disclaimer:
// This code was a mess since its very beginning.
// At least I have not made it worse adding a lot
// of complexity, though well, neither have I made it cleaner

(function($) {

  var delimiter = new Array();
  var tags_callbacks = new Array();

  var json2struct = function(str){
    var struct;
    if (str == "" || str == undefined){
      struct = new Array();
    }else{
      struct = JSON.parse(str);
    }
    return struct;
  }



  $.fn.doAutosize = function(o){
      var minWidth = $(this).data('minwidth'),
          maxWidth = $(this).data('maxwidth'),
          val = '',
          input = $(this),
          testSubject = $('#' + $(this).data('tester_id'));

      if (val === (val = input.val())) {return;}

      // Enter new content into testSubject
      var escaped = val.replace(/&/g, '&amp;').replace(/\s/g,' ').replace(/</g, '&lt;').replace(/>/g, '&gt;');
      testSubject.html(escaped);
      // Calculate new width + whether to change
      var testerWidth = testSubject.width(),
          newWidth = (testerWidth + o.comfortZone) >= minWidth ? testerWidth + o.comfortZone : minWidth,
          currentWidth = input.width(),
          isValidWidthChange = (newWidth < currentWidth && newWidth >= minWidth)
                               || (newWidth > minWidth && newWidth < maxWidth);

      // Animate width
      if (isValidWidthChange) {
          input.width(newWidth);
      }
  };

  $.fn.resetAutosize = function(options){

    var minWidth =  $(this).data('minwidth') || options.minInputWidth || $(this).width(),
        maxWidth = $(this).data('maxwidth') || options.maxInputWidth || ($(this).closest('.tagsinput').width() - options.inputPadding),
        val = '',
        input = $(this),
        testSubject = $('<tester/>').css({
            position: 'absolute',
            top: -9999,
            left: -9999,
            width: 'auto',
            fontSize: input.css('fontSize'),
            fontFamily: input.css('fontFamily'),
            fontWeight: input.css('fontWeight'),
            letterSpacing: input.css('letterSpacing'),
            whiteSpace: 'nowrap'
        }),
        testerId = $(this).attr('id')+'_autosize_tester';

    if(! $('#'+testerId).length > 0){
      testSubject.attr('id', testerId);
      testSubject.appendTo('body');
    }

    input.data('minwidth', minWidth);
    input.data('maxwidth', maxWidth);
    input.data('tester_id', testerId);
    input.css('width', minWidth);
  };

  $.fn.addTag = function(value, options) {

      options = jQuery.extend({focus:false,callback:true}, options);

      this.each(function() {
        var id = $(this).attr('id');

        var tagslist;

        var thisVal = $(this).val();

        var sophiaMode = $(this).data('sophia-mode')
        var tooltipPrefix = $(this).data('tooltip-prefix')
        var markTagsRequestedForDeletion = $(this).data('mark-for-deletion')
        var noFreeInput = $(this).data('no-free-input')

        if (sophiaMode){

          tagslist = json2struct(thisVal);

        }else{

          tagslist = thisVal.split(delimiter[id]);
          if (tagslist[0] == '') {
            tagslist = new Array();
          }
        }

        value = jQuery.trim(value);

        var skipTag = false;

        if (noFreeInput) {
          skipTag = (options['id'] == null || options['id'] == undefined) ;
          if (skipTag){
            $(this).trigger('sophia:prohibited-free-tag-term-input', [value])
          }
        }

        if (options.unique && ! skipTag) {
          skipTag = $(this).tagExist(
            ((sophiaMode) ? [options['id'], value] : value));
        }

        if(skipTag) {
          $.fn.tagsInput.getFakeInputId(this).addClass('not_valid');
        }

        if (value !='' && skipTag != true) {

          var tag = $('<span data-id="' + options['id'] + '">').addClass('tag')

          if (sophiaMode && tooltipPrefix && options['id'] && options['id'] != -1 && TooltipTable){
            var tooltip = TooltipTable.getTooltipFor(tooltipPrefix, options['id'], value);

            if (tooltip){
              $(tag).tooltip({
                'placement' : 'top',
                'trigger'   : 'hover',
                'title'     : tooltip
              });
            }
          }

          if (sophiaMode){
            if (options['id'] == null || options['id'] == undefined){
              tag.addClass('free');
            } else if (options['id'] == -1){
              tag.addClass('none');
            }
          } else {
            tag.addClass('free');
          }

          if (markTagsRequestedForDeletion && value.match(/^\s*-/)){
            tag.addClass('for-deletion');
          }

          tag.append(
              $('<span>').text(value).append('&nbsp;&nbsp;'),
              $('<a>', {
                  href  : '#',
                  title : 'Removing tag',
                  text  : 'x'
              }).click(function () {

                var tagText = escape(value);

                var removeWhat = (sophiaMode) ? [options['id'], tagText] : tagText ;

                return $('#' + id).removeTag(removeWhat);
              })
          ).insertBefore('#' + id + '_addTag');

          if (sophiaMode){
            tagslist.push([options['id'], value]);
          }else{
            tagslist.push(value);
          }

          fakeInput = $.fn.tagsInput.getFakeInputId(this)
          fakeInput.val('');

          if (options.focus) {
            fakeInput.focus();
          } else {
            fakeInput.blur();
          }

          $.fn.tagsInput.updateTagsField(this, tagslist);

          if (options.callback && tags_callbacks[id] && tags_callbacks[id]['onAddTag']) {
            var f = tags_callbacks[id]['onAddTag'];
            f.call(this, value);
          }
          if(tags_callbacks[id] && tags_callbacks[id]['onChange']) {
            var i = tagslist.length;
            var f = tags_callbacks[id]['onChange'];
            f.call(this, $(this), tagslist[i-1]);
          }
        }

      });

      return false;
    };

  $.fn.removeTag = function(value) {

    this.each(function() {

      var newTags;

      var sophiaMode = $(this).data('sophia-mode')

      var id = $(this).attr('id');
      $('#' + id + '_tagsinput .tag').remove();

      if (sophiaMode){

        var currentVal = json2struct($(this).val());

        var tagToDeleteId =   value[0];
        var tagToDeleteText = value[1];

        newTags = _.filter(currentVal, function(e){
          var tagId =   e[0];
          var tagText = e[1];

          if (tagToDeleteId == null){
            return tagToDeleteText != tagText
          } else {
            return tagToDeleteId != tagId
          }
        });

        newTags = JSON.stringify(newTags);

      }else{
        value = unescape(value);

        var old = $(this).val().split(delimiter[id]);

        newTags = '';

        for (i=0; i< old.length; i++) {
          if (old[i] != value) {
            newTags = newTags + delimiter[id] + old[i];
          }
        }
      }

      $.fn.tagsInput.importTags(this, newTags);

      if (tags_callbacks[id] && tags_callbacks[id]['onRemoveTag']) {
        var f = tags_callbacks[id]['onRemoveTag'];
        f.call(this, value);
      }


    });

    return false;
  };

  $.fn.tagExist = function(val) {
    var id = $(this).attr('id');

    var sophiaMode = $(this).data('sophia-mode');

    if (sophiaMode){

      tagToFindId   = val[0]
      tagToFindText = val[1]

      var res = _.find(json2struct($(this).val()), function(e){
        var tagId =   e[0];
        var tagText = e[1];

        if (tagToFindId == null){
          return tagToFindText == tagText
        } else {
          return tagToFindId == tagId
        }
      });

      return (res != undefined);

    }else{
      var tagslist = $(this).val().split(delimiter[id]);

      return (jQuery.inArray(val, tagslist) >= 0);
    }
  };



  // clear all existing tags and import new ones
  $.fn.importTags = function(str) {
    id = $(this).attr('id');
    $('#' + id + '_tagsinput .tag').remove();
    $.fn.tagsInput.importTags(this, str);
  }

  // add new tags
  $.fn.addTags = function(str) {
    $.fn.tagsInput.resetFakeInput(this);
    $.fn.tagsInput.addTags(this, str);
  }


  $.fn.focusFakeInput = function() {
    $.fn.tagsInput.getFakeInputId(this).focus()
  }


  $.fn.tagsInput = function(options) {
    var settings = jQuery.extend({
      interactive : true,
      defaultText : 'add a tag',
      minChars    : 0,
      width       : '300px',
      height      : '100px',
      autocomplete: {selectFirst: false },
      'hide'      : true,
      'delimiter' : ',',
      'unique'    : true,
      sophiaMode  : false,
      tooltipPrefix       : null,
      removeWithBackspace :true,
      placeholderColor    :'#666666',
      autosize            : true,
      comfortZone         : 20,
      inputPadding        : 6*2
    }, options);


    this.each(function() {
      if (settings.hide) {
        $(this).hide();
      }
      var sophiaMode = settings.sophiaMode;

      $(this).data('sophia-mode', sophiaMode);
      $(this).data('tooltip-prefix', settings.tooltipPrefix);

      var id = $(this).attr('id');
      if (!id || delimiter[$(this).attr('id')]) {
        id = $(this).attr('id', 'tags' + new Date().getTime()).attr('id');
      }

      var data = jQuery.extend({
        pid           : id,
        real_input    : '#' + id,
        holder        : '#' + id + '_tagsinput',
        input_wrapper : '#' + id + '_addTag',
        fake_input    : '#' + id + '_tag'
      }, settings);

      delimiter[id] = data.delimiter;

      if (settings.onAddTag || settings.onRemoveTag || settings.onChange || settings.onFocus || settings.onBlur) {
        tags_callbacks[id] = new Array();
        tags_callbacks[id]['onAddTag']    = settings.onAddTag;
        tags_callbacks[id]['onRemoveTag'] = settings.onRemoveTag;
        tags_callbacks[id]['onChange']    = settings.onChange;
        tags_callbacks[id]['onFocus']     = settings.onFocus;
        tags_callbacks[id]['onBlur']      = settings.onBlur;
      }

      var markup = '<div id="' + id + '_tagsinput" class="tagsinput"><div id="' + id + '_addTag">';

      if (settings.interactive) {
        markup = markup +
          '<input id="' + id + '_tag" value="" tabindex="' +
            $(this).attr('tabindex') + '" class="real-tag-input" data-default="' +
            settings.defaultText + '" />';
      }

      markup = markup + '</div><div class="tags_clear"></div></div>';

      $(markup).insertAfter(this);

      $(data.holder).css('width', settings.width);
      $(data.holder).css('min-height', settings.height);
      $(data.holder).css('height','100%');

      var realInput = $(data.real_input);

      var realInputValue = realInput.data('value');

      if (realInputValue == "" || realInputValue == null || realInputValue == undefined){
        realInputValue = realInput.val()
      }

      if (realInputValue != '') {
        $.fn.tagsInput.importTags(realInput, realInputValue);
      }

      if (settings.interactive) {
        $(data.fake_input).val($(data.fake_input).attr('data-default'));
        $(data.fake_input).css('color',settings.placeholderColor);
            $(data.fake_input).resetAutosize(settings);

        $(data.holder).bind('click',data,function(event) {
          $(event.data.fake_input).focus();
        });

        $(data.fake_input).bind('blur',data,function(event) {
          if (tags_callbacks[id] && tags_callbacks[id]['onBlur']) {
            var f = tags_callbacks[id]['onBlur'];
            f.call(this);
          }
        });


        $(data.fake_input).bind('focus',data,function(event) {

          if (tags_callbacks[id] && tags_callbacks[id]['onFocus']) {
            var f = tags_callbacks[id]['onFocus'];
            f.call(this);
          }

          if ($(event.data.fake_input).val()==$(event.data.fake_input).attr('data-default')) {
            $(event.data.fake_input).val('');
          }

          $(event.data.fake_input).css('color','#000000');
        });

        if (settings.autocomplete_url != undefined) {
          autocomplete_options = {source: settings.autocomplete_url};
          for (attrname in settings.autocomplete) {
            autocomplete_options[attrname] = settings.autocomplete[attrname];
          }

          if (jQuery.Autocompleter !== undefined) {
            $(data.fake_input).autocomplete(settings.autocomplete_url, settings.autocomplete);
            $(data.fake_input).bind('result',data,function(event,data,formatted) {
              if (data) {
                $('#'+id).addTag(data[0] + "",{ focus:true, unique:(settings.unique)});
              }
              });
          } else if (jQuery.ui.autocomplete !== undefined) {

            var extraParamForAutocompletion = settings.extraParamForAutocompletion;

            var urlSource = autocomplete_options.source;

            $(data.fake_input).autocomplete({

              source: function(request, response) {

                var parameters = {
                  term       : request.term,
                  currentVal : $(data.real_input).val()
                };

                if (extraParamForAutocompletion){
                  parameters.extra = $(extraParamForAutocompletion).val();
                }

                $.ajax({
                  url: urlSource,
                  dataType: "json",
                  data: parameters,
                  success: function(data) {
                    response(data);
                  }
                });
              }

            });

            $(data.fake_input).bind('autocompleteselect',data,function(event,ui) {
              $(event.data.real_input).addTag(
                ui.item.name,
                {
                  focus:true,
                  id: ui.item.id,
                  unique:(settings.unique)
                }
              );
              return false;

            });
          }


        } else {
            // if a user tabs out of the field, create a new tag
            // this is only available if autocomplete is not used.
            $(data.fake_input).bind('blur',data,function(event) {
              var d = $(this).attr('data-default');
              if ($(event.data.fake_input).val()!='' && $(event.data.fake_input).val()!=d) {
                if( (event.data.minChars <= $(event.data.fake_input).val().length) && (!event.data.maxChars || (event.data.maxChars >= $(event.data.fake_input).val().length)) )
                  $(event.data.real_input).addTag($(event.data.fake_input).val(),{focus:true,unique:(settings.unique)});
              } else {
                $(event.data.fake_input).val($(event.data.fake_input).attr('data-default'));
                $(event.data.fake_input).css('color', settings.placeholderColor);
              }
              return false;
            });

        }
        // if user types a comma, create a new tag
        $(data.fake_input).bind('keypress',data,function(event) {
          if (event.which==event.data.delimiter.charCodeAt(0) || event.which==13 ) {
              event.preventDefault();
            if( (event.data.minChars <= $(event.data.fake_input).val().length) && (!event.data.maxChars || (event.data.maxChars >= $(event.data.fake_input).val().length)) )
              $(event.data.real_input).addTag($(event.data.fake_input).val(),{focus:true,unique:(settings.unique)});
              $(event.data.fake_input).resetAutosize(settings);
            return false;
          } else if (event.data.autosize) {
            $(event.data.fake_input).doAutosize(settings);
          }
        });

        //Delete last tag on backspace
        data.removeWithBackspace && $(data.fake_input).bind('keydown', function(event) {

          if(event.keyCode == 8 && $(this).val() == '') {
            event.preventDefault();
            var id = $(this).attr('id').replace(/_tag$/, '');

            var lastTag = $(this).closest('.tagsinput').find('.tag:last');

            var removeWhat;

            lastTagText = escape(lastTag.text().replace(/[\s]+x$/, ''));

            if (sophiaMode){
              removeWhat = [lastTag.data('id'), lastTagText];
            }else{
              removeWhat = lastTagText;
            }
            $('#' + id).removeTag(removeWhat);

            $(this).trigger('focus');
          }
        });

        $(data.fake_input).blur();

        //Removes the not_valid class when user changes the value of the fake input
        if(data.unique) {
          $(data.fake_input).keydown(function(event){
            if(event.keyCode == 8 || String.fromCharCode(event.which).match(/\w+|[áéíóúÁÉÍÓÚñÑ,/]+/)) {
              $(this).removeClass('not_valid');
            }
          });
        }
      } // if settings.interactive
    });

    return this;

  };

  $.fn.tagsInput.updateTagsField = function(obj, tagslist) {

    var id = $(obj).attr('id');

    var sophiaMode = $(obj).data('sophia-mode');

    var newValue;
    if (sophiaMode){

      newValue = JSON.stringify(tagslist);

    }else{
      newValue = tagslist.join(delimiter[id]);
    }

    $(obj).val(newValue);

  };


  $.fn.tagsInput.getFakeInputId = function(obj) {
    var fakeInputId = '#' + $(obj).attr('id') + "_tag";
    return $(fakeInputId);
  }

  $.fn.tagsInput.resetFakeInput = function(obj) {
    $.fn.tagsInput.getFakeInputId(obj).removeClass('not_valid')
  }

  $.fn.tagsInput.addTags = function(obj, val) {

    var id = $(obj).attr('id');
    var tags;
    var sophiaMode = $(obj).data('sophia-mode');

    if (sophiaMode){

      if (val instanceof Array) {
        tags = val;
      }else{
        tags = json2struct(val);
      }

    }else{

      tags = val.split(delimiter[id]);

    }

    for (i = 0; i < tags.length; i++){
      if (sophiaMode){
        $(obj).addTag(tags[i][1], {focus:false, callback:false, id: tags[i][0]});
      }else{
        $(obj).addTag(tags[i],{focus:false, callback:false});
      }
    }

    if(tags_callbacks[id] && tags_callbacks[id]['onChange']){
      var f = tags_callbacks[id]['onChange'];
      f.call(obj, obj, tags[i]);
    }

  };


  $.fn.tagsInput.importTags = function(obj, val) {
    $(obj).val('');
    $.fn.tagsInput.addTags(obj, val);
  };



})(jQuery);

