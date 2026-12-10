$(function(){
	hljs.configure({
		useBR: false,
		tabReplace: '    ' // 4 spaces
		// classPrefix: ''
	});
	
    $.fn.draggable = function(opt) {
        opt = $.extend({handle:"",cursor:"move"}, opt);

        if(opt.handle === "") {
            var $el = this;
        } else {
            var $el = this.find(opt.handle);
        }

        return $el.css('cursor', opt.cursor).on("mousedown", function(e) {
            if(opt.handle === "") {
                var $drag = $(this).addClass('draggable');
            } else {
                var $drag = $(this).addClass('active-handle').parent().addClass('draggable');
            }
            var z_idx = $drag.css('z-index'),
                drg_h = $drag.outerHeight(),
                drg_w = $drag.outerWidth(),
                pos_y = $drag.offset().top + drg_h - e.pageY,
                pos_x = $drag.offset().left + drg_w - e.pageX;
            $drag.css('z-index', 1000).parents().on("mousemove", function(e) {
                $('.draggable').offset({
                    top:e.pageY + pos_y - drg_h,
                    left:e.pageX + pos_x - drg_w
                }).on("mouseup", function() {
                    $(this).removeClass('draggable').css('z-index', z_idx);
                });
            });
            e.preventDefault(); // disable selection
        }).on("mouseup", function() {
            if(opt.handle === "") {
                $(this).removeClass('draggable');
            } else {
                $(this).removeClass('active-handle').parent().removeClass('draggable');
            }
        });
    }
	
	function defaultValue(obj){
		switch(obj.type){
			case "TextControl":
				switch(obj.textType){
					case "LM.GUI.FIELD_FLOAT":
					case "LM.GUI.FIELD_UFLOAT":
					case "LM.GUI.FIELD_INT":
					case "LM.GUI.FIELD_UINT":
						return 0;
					case "LM.GUI.FIELD_TEXT":
					case "LM.GUI.FIELD_NODIGITS":
						return "Default";
				}
				break;
			case "CheckBox":
				return false;
		}
	}
	
	function defineControlNameSuffix(type){
		switch(type){
			case "TextControl":
				return "Input";
			case "DynamicText":
				return "Text";
			case "RadioButton":
				return "RadioButton";
			case "CheckBox":
				return "Checkbox";
			case "Button":
				return "Button";
			case "ImageButton":
				return "ImageButton";
			case "Divider":
				return "Divider";
			case "PopupDialog":
				return "Popup";
		}
		return type;
	}
	
	$('.floating-panel').each(function(){
		$(this).draggable({handle: $(this).children().first()})
	});
	
	$('body').on('focus', '[contenteditable]', function() {
		var $this = $(this);
		$this.data('before', $this.html());
		return $this;
	}).on('blur keyup paste input', '[contenteditable]', function() {
		var $this = $(this);
		if ($this.data('before') !== $this.html()) {
			$this.data('before', $this.html());
			$this.trigger('change');
		}
		return $this;
	});
		
	
	$('input[name="type"]').change(function(){
		var type = ($(this).val());
		switch(type){
			case "button":
				$('#tool_controls').hide();
				$('#button_controls').show().find('.cursor, .sz-container').last().click();
				break;
			case "tool":
				$('#tool_controls').show().find('.cursor, .sz-container').last().click();
				$('#button_controls').hide();
				break;
		}
	});
	
	$('input[name="enableDialog"]').change(function(){
		var b = $(this).prop('checked');
		$('#buttonDialogHolder').toggle(b);
	});
	
	$('#ui_label').change(function(){
		$('#buttonDialogPanelHolder>.panel-title').text($(this).val());
	});
	
	function getCaretPosition(editableDiv) { // https://stackoverflow.com/questions/3972014/get-caret-position-in-contenteditable-div
	  var caretPos = 0,
		sel, range;
	  if (window.getSelection) {
		sel = window.getSelection();
		if (sel.rangeCount) {
		  range = sel.getRangeAt(0);
		  if (range.commonAncestorContainer.parentNode == editableDiv) {
			caretPos = range.endOffset;
		  }
		}
	  } else if (document.selection && document.selection.createRange) {
		range = document.selection.createRange();
		if (range.parentElement() == editableDiv) {
		  var tempEl = document.createElement("span");
		  editableDiv.insertBefore(tempEl, editableDiv.firstChild);
		  var tempRange = range.duplicate();
		  tempRange.moveToElementText(tempEl);
		  tempRange.setEndPoint("EndToEnd", range);
		  caretPos = tempRange.text.length;
		}
	  }
	  return caretPos;
	}
	
	
	$('.property-value[contenteditable]').change(function(){
		// https://stackoverflow.com/questions/24115860/set-caret-position-at-a-specific-position-in-contenteditable-div
		var $this = $(this);
		var property = $this.attr('data-property');
		var maxLength = 50;
		var onlyWordChars = $this.attr('data-datatype')==='onlyWordChars';
		var additionalEvent = $this.attr('data-event');
		
		var caret = getCaretPosition(this);
		$this.text($this.text().replace(/(\r\n|\r|\n)/g, ""));
		if(onlyWordChars) $this.text($this.text().replace(/[^.\w]/g, ''));
		if(maxLength) $this.text($this.text().substr(0, maxLength));
		var len = $this.text().length;
		if(caret >= len) caret = len;
		var textNode = $this[0].firstChild;
		var range = document.createRange();
		range.setStart(textNode, caret);
		range.setEnd(textNode, caret);
		var sel = window.getSelection();
		sel.removeAllRanges();
		sel.addRange(range);
		
		var currentId = $this.parents('.properties-window').first().data('currentId');
		var $li = $('#'+currentId);
		// $li.data(property, $this.text());
		$li.trigger('changeProperty', [property, $this.text()]);
		if(additionalEvent) $li.trigger(additionalEvent); 
		// console.log("Change happened on id " + currentId);
	});
	
	$('.alignmentProperty').change(function(){
		var currentId = $(this).parents('.properties-window').first().data('currentId');
		var $li = $('#'+currentId);
		var val = $(this).val();
		$li.trigger('changeAlignment', [val]);
	});
	
	$('.textTypeProperty').change(function(){
		var currentId = $(this).parents('.properties-window').first().data('currentId');
		var $li = $('#'+currentId);
		var val = $(this).val();
		$li.trigger('changeTextType', [val]);
		$li.click();
	});
	
	$('.boolean-property-select').change(function(){
		var $parent = $(this).parents('.properties-window').first();
		var currentId = $parent.data('currentId');
		var $li = $('#'+currentId);
		var property = $(this).attr('data-property');
		var val = $(this).val();
		$li.trigger('changeProperty', [property, val]);
		
		if(property == 'actAsCheckbox'){		
			if(val === 'false'){
				$li.removeData('variable');
				$li.removeData('value');
			}
		}
		
		$li.click();
	});
	
	$('.paddingProperty').on('change keyup mouseup input', function(evt){
		evt.stopPropagation();
		var currentId = $(this).parents('.properties-window').first().data('currentId');
		var $li = $('#'+currentId);
		var val = $(this).val();
		$li.trigger('changePadding', [val]);
	});
	
	$('.widthProperty').on('change keyup mouseup input', function(){
		var currentId = $(this).parents('.properties-window').first().data('currentId');
		var $li = $('#'+currentId);
		var val = $(this).val();
		$li.trigger('changeWidth', [val]);
	});
	
	$('.verticalProperty').change(function(){
		var currentId = $(this).parents('.properties-window').first().data('currentId');
		var $li = $('#'+currentId);
		var val = ($(this).val() === "true")? true : false;
		$li.trigger('changeVertical', [val]);
	});
	
	$('.lockOpenProperty').change(function(){
		var currentId = $(this).parents('.properties-window').first().data('currentId');
		var $li = $('#'+currentId);
		$li.trigger('changeLockOpen', [$(this).prop('checked')]);
	});
	
	$('.deleteCheckbox').change(function(){
		var checked = $(this).prop('checked');
		var $deleteButton = $(this).parents('table').first().find('.deleteButton').first();
		if(checked){
			$deleteButton.fadeIn(100);
		} else {
			$deleteButton.hide();
		}
	});
	
	function showPropertyRows(propertyWindowId, properties){
		var $propertiesWindow = $('#' + propertyWindowId);
		$.each(properties, function(i, property){
			$propertiesWindow.find('.sz-properties-table tr.'+property).show();
		});
	}
		
	function li2properties(propertyWindowId, liId){
		var $propertiesWindow = $('#' + propertyWindowId);
		$propertiesWindow.find('.deleteCheckbox').prop('checked', false).trigger('change');
		$propertiesWindow.data('currentId', liId);
		var $li = $('#'+liId);
		var $parentBlock = $li.parent('ul').parent('li.element-block');
		if($parentBlock[0]){
			$propertiesWindow.find('.select-parent-holder').first().show();
			$propertiesWindow.find('.select-parent').first().click(function(){
				$parentBlock.click();
			});
		} else {
			$propertiesWindow.find('.select-parent').first().click(function(){
				return false;
			});
			$propertiesWindow.find('.select-parent-holder').hide();	
		}
		$propertiesWindow.find('.sz-properties-table tr').hide();
		$propertiesWindow.find('.property-value').val("").prop('checked', false);
		$propertiesWindow.find('[contenteditable]').html("");
		var data = $li.data();
		if(data){
			$.each(data, function(property, value){
				$propertiesWindow.find('[data-property="'+property+'"]').val(value);
				$propertiesWindow.find('[data-property="'+property+'"][contenteditable]').html(value + "");
				$propertiesWindow.find('[data-property="'+property+'"][type="checkbox"]').prop('checked', value);
			});
		}
				
		var type = $li.data('type');
		$propertiesWindow.find('.propertiesHeader').first().html(type);
		switch(type){
			case 'cursor':
				var direction = $li.parent().hasClass('vertical')? "Vertical" : "Horizontal";
				var headerText = direction + ' Block';
				var $parentLi = $li.parents('.sz-container').first();
				if($parentLi[0]){
					// $propertiesWindow.find('.comment').html($parentLi.data('comment'));	
				} else {
					headerText = 'Main Block ('+direction+')';
					// $propertiesWindow.find('tr.tooltip').eq(7).hide(); // hide tooltip for the top ul
					// $propertiesWindow.find('tr').eq(8).hide(); // hide comment for the top ul
				}
				$propertiesWindow.find('.propertiesHeader').first().text(headerText);
				break;
			case 'block':
				var direction = $li.children('ul').first().hasClass('vertical')? "Vertical" : "Horizontal";
				$propertiesWindow.find('.propertiesHeader').first().html(direction + ' Block');
				showPropertyRows(propertyWindowId, ["comment"]);
				break;
			case 'ImageButton':
				showPropertyRows(propertyWindowId, ["actAsCheckbox", "path", "recolor", "name", "message", "tooltip", "alignment", "padding", "comment"]);
				if($li.data('actAsCheckbox') === 'true'){
					showPropertyRows(propertyWindowId, ["variable", "value"]);
				}
				break;
			case 'CheckBox':
			case 'RadioButton':
				showPropertyRows(propertyWindowId, ["variable", "value"]);
			case 'Button':				
				showPropertyRows(propertyWindowId, ["name", "label", "message", "tooltip", "alignment", "padding", "comment"]);
				break;
			case 'TextControl':
				showPropertyRows(propertyWindowId, ["name", "label", "message", "tooltip", "alignment", "padding", "textType", "initialText", "variable", "value", "comment", "width"]);		
				break;
			case 'DynamicText':
				showPropertyRows(propertyWindowId, ["name", "label", "message", "tooltip", "alignment", "padding", "comment"]);
				break;
			case 'Menu':
				showPropertyRows(propertyWindowId, ["name", "label", "message", "tooltip", "alignment", "padding", "width", "comment"]);
				break;
			case 'PopupDialog':
				showPropertyRows(propertyWindowId, ["name", "label", "message", "tooltip", "alignment", "padding", "comment", "dialogName"]);
				break;
			case 'Padding':
				showPropertyRows(propertyWindowId, ["padding"]);
				break;
			case 'Divider':
				showPropertyRows(propertyWindowId, ["padding", "vertical"]);
				break;
		}
	}
	
	function moveLi(liId, forward){
		if(forward === undefined) forward = false;
		var $li = $('#'+liId);
		if(forward){
			$li.insertAfter($li.next());
		} else {
			$li.insertBefore($li.prev());
		}
		movePopups();
	}
	
	function getAlignmentByConstant(con){
		switch(con){
			case "LM.GUI.ALIGN_CENTER":
				return "align-center";
			case "LM.GUI.ALIGN_BOTTOM":
				return "align-bottom";
			case "LM.GUI.ALIGN_TOP":
				return "align-top";
			case "LM.GUI.ALIGN_LEFT":
				return "align-left";
			case "LM.GUI.ALIGN_RIGHT":
				return "align-right";
			case "LM.GUI.ALIGN_FILL":
				return "align-fill";
		}
	}
		
	$('.moveBack').click(function(evt){
		evt.stopPropagation();
		var currentId = $(this).parents('.properties-window').first().data('currentId');
		moveLi(currentId);
	});
	
	$('.moveForward').click(function(evt){
		evt.stopPropagation();
		var currentId = $(this).parents('.properties-window').first().data('currentId');
		moveLi(currentId, true);
	});
	
	$('.deleteButton').click(function(){
		var currentId = $(this).parents('.properties-window').first().data('currentId');
		var $li = $('#'+currentId);
		var $nextToActivate = $li.prev();
		if(!$nextToActivate[0]) $nextToActivate = $li.next();
		if(!$nextToActivate[0]) return false;
		$li.remove();
		$nextToActivate.click();
	});
	
	function createGuiElement(targetCanvasId, type, param){
		var statisticsId = $('#' + targetCanvasId).attr('data-statistics');
		var $statistics = $('#' + statisticsId);
		var $totalCounter = $statistics.find('.totalElementsCount').first();
		var id = targetCanvasId + '_li_' + $totalCounter.trigger('increment').text();
		var $active = $('#' + targetCanvasId + ' .active').first();
		var parentAlignment = $active.parents('.sz-container').first().data('alignment');
		var alignment = parentAlignment ? parentAlignment : "LM.GUI.ALIGN_LEFT";
		var $li = $(document.createElement('li'))
			.insertAfter($active)
			.attr({'id': id, 'data-type': type})
			.data({'type': type, 'alignment': alignment, 'padding':0, 'comment':'', tooltip:''})
			.addClass('sz-container')
			.addClass(getAlignmentByConstant(alignment))
			.click(function(evt){
				evt.stopPropagation();
				$('#' + targetCanvasId + ' .active').removeClass('active');
				$(this).addClass('active');
				var propertiesId = $(this).parents('.gui-canvas').first().attr('data-properties');
				li2properties(propertiesId, id);
			})
			.on('changeLabel', function(evt){
				evt.stopPropagation();
				var $this = $(this);
				var labelText = $this.data('label');
				var $label = $this.find('.label').first();
				$label.text(labelText);
			})
			.on('changeAlignment', function(evt, newAlignment){
				evt.stopPropagation();
				// console.log(newAlignment);
				var newAlignmentClass = getAlignmentByConstant(newAlignment);
				var $this = $(this);
				// if($this.data('type') != 'block'){
					$this.removeClass (function (index, className) {
						return (className.match (/(^|\s)align-\S+/g) || []).join(' ');
					})
					.addClass(newAlignmentClass)
				// }
				$this.data('alignment', newAlignment);
				// $('#cursor').data('alignment', newAlignment);
			})
			.on('changePadding', function(evt, newPadding){
				evt.stopPropagation();
				// TODO: Add correct handling of padding depending on the alignment property
				var $this = $(this);
				var cssProperty = 'padding-left';
				if($this.parents('ul').first().hasClass('horizontal')) cssProperty = 'padding-top';
				// console.log(cssProperty);
				$this.css(cssProperty, newPadding + 'px');
				$this.data('padding', newPadding);
			})
			.on('changeProperty', function(evt, property, value){
				evt.stopPropagation();
				$(this).data(property, value);
			});		
		// end var $li = ...	
		$li.prev('.cursor').remove();
		
		switch(type){
			case "CheckBox":
				var checkBoxCount = $statistics.find('.checkboxesCount').first().trigger('increment').text();
				$li.addClass('element-checkbox').data({name: 'checkbox_' + checkBoxCount, label: 'Boolean ' + checkBoxCount, message: '0', value: false});
				$(document.createElement('span')).addClass('checkbox').click(function(evt){
					// evt.stopPropagation();
					var checked = $li.data('value');
					var newState = !checked;
					$li.data('value', newState);
					$(this).toggleClass('checked', newState);
				}).appendTo($li);
				var $label = $(document.createElement('span')).addClass('label').appendTo($li);
				$li.trigger('changeLabel').click();
				break;
			case "Button":
				var buttonsCount = $statistics.find('.buttonsCount').first().trigger('increment').text();
				$li.addClass('element-button').data({name: 'button_' + buttonsCount, label: 'Button ' + buttonsCount, message: 'BUTTON_' + buttonsCount});
				var $button = $(document.createElement('div')).addClass('button').appendTo($li);
				var $label = $(document.createElement('span')).addClass('label').appendTo($button);
				$li.trigger('changeLabel').click();
				break;
			case "ImageButton":
				var imageButtonsCount = $statistics.find('.imageButtonsCount').first().trigger('increment').text();
				var path_string = 'ScriptResources/';
				var filename = $('#filename').val();
				if(filename != ""){
					path_string += filename + '/';
				} else {
					path_string += 'my_script_name/';
				}
				path_string += 'image' + imageButtonsCount; // + '.png'; - extension is not needed
				$li.addClass('element-image-button').data({name: 'imageButton_' + imageButtonsCount, label: 'Image Button ' + imageButtonsCount, message: 'IMG_BUTTON_' + imageButtonsCount, actAsCheckbox: 'true', recolor: 'true', path: path_string, variable: 'imgBoolean_' + imageButtonsCount, value: 'true'});
				var $imageButton = $(document.createElement('div')).addClass('image-button').appendTo($li);
				$li.trigger('changeLabel').click();
				break;
			case "TextControl":
				var textControlsCount = $statistics.find('.textControlsCount').first().trigger('increment').text();
				$li.addClass('element-text-control').data({name: 'text_control_' + textControlsCount, label: 'Text Control ' + textControlsCount + ':', width: '0', message: '0', 'initialText': '0.0000'});
				var $div = $(document.createElement('div')).appendTo($li);
				var $label = $(document.createElement('span')).addClass('label').appendTo($div);
				$(document.createElement('div')).addClass('text').appendTo($div);
				$li.on('changeText', function(evt){
					evt.stopPropagation();
					var $this = $(this);
					var newText = $this.data('initialText');
					var $text = $this.find('.text').first();
					$text.html(newText);
				});
				$li.on('changeTextType', function(evt, newType){
					evt.stopPropagation();
					var $this = $(this);
					$this.data('textType', newType);
					$this.data('value', defaultValue($li.data()));
				});
				$li.on('changeWidth', function(evt, newWidth){
					var $this = $(this);
					var $text = $this.find('.text').first();
					if(newWidth < 1){
						$text.removeClass('width-overriden');
						$text.css({width: 'auto'});
					} else {
						$text.addClass('width-overriden');
						$text.css('width', newWidth + 'px');
					}
					$this.data('width', newWidth);
				});
				$li.trigger('changeLabel').trigger('changeTextType', ['LM.GUI.FIELD_FLOAT']).trigger('changeText').click();
				break;
			case "DynamicText":
				var dynamicTextsCount = $statistics.find('.dynamicTextsCount').first().trigger('increment').text();
				$li.addClass('element-dynamic-text').data({name: 'dynamic_text_' + dynamicTextsCount, label: 'Dynamic Text ' + dynamicTextsCount});
				var $label = $(document.createElement('div')).addClass('label').appendTo($li);
				$li.trigger('changeLabel').click();
				break;
			case "RadioButton":
				var radioButtonsCount = $statistics.find('.radioButtonsCount').first().trigger('increment').text();
				$li.addClass('element-radio-button').data({name: 'radioButton_' + radioButtonsCount, label: 'Radio Button ' + radioButtonsCount, message: '0', value: false});
				$(document.createElement('span')).addClass('radio-button').click(function(evt){
					// evt.stopPropagation();
					var checked = $li.data('value');
					var newState = !checked;
					$li.data('value', newState);
					$(this).toggleClass('checked', newState);
				}).appendTo($li);
				var $label = $(document.createElement('span')).addClass('label').appendTo($li);
				$li.trigger('changeLabel').click();
				break;
			case "Menu":
				var menusCount = $statistics.find('.menusCount').first().trigger('increment').text();
				$li.addClass('element-menu').data({name: 'menu_' + menusCount, label: 'Menu ' + menusCount, message: '0', width:120});
				var $menu = $(document.createElement('div')).addClass('menu').appendTo($li);
				var $label = $(document.createElement('span')).addClass('label').appendTo($menu);
				$(document.createElement('div')).addClass('menu-arrow').appendTo($menu);
				$li.on('changeWidth', function(evt, newWidth){
					var $this = $(this);
					var $menu = $this.find('.menu').first();
					$menu.css('width', newWidth + 'px');
					$this.data('width', newWidth);
				});
				$li.trigger('changeWidth', [120]).trigger('changeLabel').click();
				break;
			case "PopupDialog":
				var popupDialogsCount = $statistics.find('.popupDialogsCount').first().trigger('increment').text();
				$li.addClass('element-popup-dialog').data({name: 'popup_dialog_' + popupDialogsCount, dialogName: 'dialog_' + popupDialogsCount, label: 'Popup Dialog ' + popupDialogsCount, lockOpen: false, message: '0'});
				var $menu = $(document.createElement('div')).addClass('menu').appendTo($li);
				var $label = $(document.createElement('span')).addClass('label').appendTo($menu);
				$(document.createElement('div')).addClass('menu-arrow').appendTo($menu);
				var $dialog = $(document.createElement('div')).addClass('popup-dialog').data('parentId', id).appendTo($li);
				var liPosition = $li.position();
				$dialog.css({left: liPosition.left, top: liPosition.top + 32});
				// var $label = $(document.createElement('span')).addClass('label').appendTo($dialog);
				var $ul = $(document.createElement('ul')).addClass('vertical sz-container topLevelDialog').appendTo($dialog);
				var cursorId = "cursor_" + Math.floor(Math.random() * 1000000);
				var $cursor = $(document.createElement('li')).addClass('cursor').attr('id', cursorId);
				$cursor.appendTo($ul).data({type:'cursor'}).click(function(evt){
					evt.stopPropagation();
					$('#' + targetCanvasId + ' .active').removeClass('active');
					$(this).addClass('active');
					li2properties($(this).parents('.gui-canvas').first().attr('data-properties'), $(this).attr('id'));
				})
				.click();
				$li.on('changeDialogName', function(evt, newDialogName){
					evt.stopPropagation();
					$(this).data('dialogName', newDialogName);
				}).on('changeLockOpen', function(evt, newLockOpen){
					evt.stopPropagation();
					$(this).data('lockOpen', newLockOpen);
				});
				$li.trigger('changeLabel');
				break;
			case "Padding":
				$li.addClass('element-padding');
				$(document.createElement('div')).appendTo($li);
				
				$li.off('changePadding')
				.on('changePadding', function(evt, newPadding){
					evt.stopPropagation();
					var $this = $(this);
					var cssProperty = 'height';
					if($this.parents('ul').first().hasClass('horizontal')) cssProperty = 'width';
					$this.children().first().css(cssProperty, Number(newPadding) + 'px');
					$this.data('padding', newPadding);
				});
				
				$li.trigger('changePadding', [20]).click();
				break;
			case "Divider":
				$li.addClass('element-divider');
				$(document.createElement('hr')).addClass('divider-rule').appendTo($li);
				var vertical = false;
				if($li.parents('ul').first().hasClass('horizontal')) vertical = true;
				$li.data('vertical', vertical);
				$li.on('changeVertical', function(evt, newVertical){
					evt.stopPropagation();
					var $this = $(this);
					$this.data('vertical', newVertical);
					if(newVertical){
						$this.removeClass('horizontal').addClass('vertical');
					} else {
						$this.addClass('horizontal').removeClass('vertical');
					}
				});
				
				$li.trigger('changeAlignment', ["LM.GUI.ALIGN_FILL"]).trigger('changeVertical', [vertical]).click();
				break;
			case "block":
				$li.addClass('element-block');
				var vertical = (param == 'vertical') ? true : false;
				$li.data('vertical', vertical);
				// var $selectionHelper = $(document.createElement('div')).html('Select Block').addClass('selection-helper').appendTo($li);
				var $ul = $(document.createElement('ul')).addClass(param).appendTo($li);
				var cursorId = "cursor_" + Math.floor(Math.random() * 1000000);
				var $cursor = $(document.createElement('li')).addClass('cursor').attr('id', cursorId);
				$cursor.appendTo($ul).data({type:'cursor'}).click(function(evt){
					evt.stopPropagation();
					$('#' + targetCanvasId + ' .active').removeClass('active');
					$(this).addClass('active');
					li2properties($(this).parents('.gui-canvas').first().attr('data-properties'), $(this).attr('id'));
				}).click();
				break;
		}
		if($label){ // this will be undefined if the element doesn't have a label
			$label.dblclick(function(){
				makeLabelEditable($(this));
			});
			$li.click();
			$label.dblclick();
		}
		
		movePopups();
	}
	
	function movePopups(){
		$('.popup-dialog').each(function(){
			var parentPosition = $('#' + $(this).data("parentId")).position();
			$(this).css({left: parentPosition.left});
		});
	}
	
	function camelize(str) { // https://stackoverflow.com/questions/2970525/converting-any-string-into-camel-case
		var result = str.replace(/(?:^\w|[A-Z]|\b\w)/g, function(letter, index) {
		return index == 0 ? letter.toLowerCase() : letter.toUpperCase();
		}).replace(/\s+|\W+/g, '');
		return result;
	}
	
	function makeLabelEditable($label){
		var w = $label.width();
		$label.hide();
		var $form = $(document.createElement('form')).addClass('inline-label-edit-form').insertAfter($label).submit(function(evt){
			evt.preventDefault();
			$(this).children('input').first().blur();
		});
		$(document.createElement('input')).attr('type', 'text').addClass('inline-label-edit').addClass('label').appendTo($form).val($label.text()).width(w).select().blur(function(){
			var $this = $(this);
			var $li = $label.parents('.sz-container').first();
			var type = $li.data('type');
			var newLabel = $this.val();
			var variableName = camelize(newLabel);
			var controlName = variableName + defineControlNameSuffix(type);
			$li.data({'label': newLabel, 'name': controlName}).trigger('changeLabel');
			
			var propertiesPanelId = $label.parents('.gui-canvas').first().attr('data-properties');
			if($('#'+propertiesPanelId).find('[data-property="variable"]').is(':visible')){
				$li.data({'variable': variableName});
			}

			if($('#'+propertiesPanelId).find('[data-property="dialogName"]').is(':visible')){
				var dialogName = variableName + "Dialog";
				$li.data({'dialogName': dialogName});
			}
			
			if(type == 'Button' || type == 'RadioButton' || type == 'TextControl' || type == 'CheckBox'){
				var messageName = newLabel.replace(/\s/g, '_').replace(/[^.\w]/g, '').toUpperCase();
				$li.data('message', messageName);
			}
			
			$li.click();
			
			$label.show();
			$form.remove();
		}).on('input', function(){
			var $this = $(this);
			$label.text($this.val());
			var w = $label.width()+2;
			$this.width(w);
			var $li = $label.parents('.sz-container').first();
			if($li.data('type') == 'Menu'){
				$li.trigger('changeWidth', [w + 30]);
			}
		});
	}
	
	$('.tools-button').click(function(){
		var $this = $(this);
		var targetId = $this.parent().attr('data-target');
		var guiElement = $this.attr('data-element');
		var guiElementParam = $this.attr('data-element-param');
		createGuiElement(targetId, guiElement, guiElementParam);
	});
	
	$('.count').on('increment', function(evt){
		evt.stopPropagation();
		var $this = $(this);
		$this.html(Number($this.text())+1);
	});
	
	function ul2js($ul){
		var result = [];
		$ul.children('.sz-container').each(function(){
			result.push(li2js($(this)));
		});
		return result;
	}
	
	function li2js($li){
		var data = $li.data();
		if(data.type == 'block'){
			data.elements = ul2js($li.children('ul').first());
		} else if (data.type == 'PopupDialog'){
			var $dialog = $li.find('.popup-dialog').first();
			data.dialog = $dialog.data();
			data.dialog.name = data.dialogName;
			data.dialog.elements = ul2js($dialog.children('ul').first());
		}
		return data;
	}
	
	function createObject(){
		var obj = {};
		obj.type = $('input[name="type"]:checked').val();
		$('.setting').each(function(){
			var $this = $(this);
			if($this.attr('type') == 'checkbox'){
				obj[$this.attr('name')] = $this.prop('checked');
			} else {
				obj[$this.attr('name')] = $this.val();
			}
		});
		var $toolPanel = $('#toolPanel');
		if($toolPanel.is(':visible')) obj.toolPanel = ul2js($toolPanel.children('ul').first());
		
		var $buttonDialogPanel = $('#buttonDialogPanel');
		if($buttonDialogPanel.is(':visible')){
			var dialog = {};
			dialog.name = $('#script_name').val() + 'Dialog';
			dialog.ui_label = $('#ui_label').val();
			dialog.elements = ul2js($buttonDialogPanel.children('ul').first());
			obj.buttonDialog = dialog;
		}
		return obj;
	}
	
	function createJson(){		
		return JSON.stringify(createObject(), null, 4);
	}
	
	$('#download').click(function(){
		var json = createJson();
		var filename = $('#filename').val();
		if(filename == "") filename = "test"
		var xhr = new XMLHttpRequest();
		xhr.open('POST', 'script_constructor/generate', true);
		xhr.responseType = 'blob';
		xhr.onload = function(e) {
			if (this.status == 200) {
				// Note: .response instead of .responseText
				var blob = new Blob([this.response], {type: 'application/octet-stream'});
				var link=document.createElement('a');
				link.target = '_blank';
				link.href=window.URL.createObjectURL(blob);
				link.download=filename+".lua";
				link.click();      
			} else {
				console.log(this);
			}
		};

		xhr.send(json);

		// $.redirect('new_script_ajax.php', obj);
	});
		
	$('#preview').click(function(){
		var json = createJson();
		// console.log(json);
		var $shroud = $(document.createElement('div')).addClass('shroud').appendTo('body');
		$(document.createElement('img')).attr('src', 'images/throbber.gif').addClass('throbber').appendTo('body');
		$.ajax({
			url: "script_constructor/generate?pre=true",
			method: "post",
			data: json,
			success: function(data){
				$('.throbber').remove();
				var $preview = $(document.createElement('div')).addClass('preview').appendTo('body');
				var $code = $(document.createElement('div')).addClass('code lua hljs').html(data).appendTo($preview);
				highlightCodeBlocks();
				$preview.fadeIn(300);
			}
		});
		$shroud.click(function(){
			$('.preview').remove();
			$('.shroud').remove();
			$('.throbber').remove();
		});
	});
	
	$('#cancel').click(function(){
		window.location.assign("introduction");
	});
	
	
	$('#tool_cursor').data({type:'cursor'})
	li2properties('buttonDialogProperties', 'button_cursor');
	li2properties('toolProperties', 'tool_cursor');
	
	//DEBUG:
	// $('#filename').val('sz_test');
	// $('#creator').val('Stan');
	// $('#description').val('test test test');
	// $('#script_name').val('SZ_TestScript');
	// $('#ui_label').val('SZ Test Script');
	// $('input[name="type"][value="button"]').click();
	
});