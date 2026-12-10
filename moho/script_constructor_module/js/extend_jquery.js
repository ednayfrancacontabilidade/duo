function highlightCodeBlocks(){
	hljs.configure({
		useBR: false,
		tabReplace: '    ' // 4 spaces
		// classPrefix: ''
	});
	
	$('.code').each(function(i, block) {
	  hljs.highlightBlock(block);
	});
	
	$('.code').before(
		$(document.createElement('div')).addClass('select-code-wrapper').append(
			$(document.createElement('a')).html('Select').attr('href', '#').addClass('select-code-link').click(function (evt) {
				evt.preventDefault();
				var selection = window.getSelection();
				var range = document.createRange();
				range.selectNodeContents($(this).parent().next()[0]);
				selection.removeAllRanges();
				selection.addRange(range);
			})
		)
	);
}

function objectifyForm(formArray) {
    var returnArray = {};
    for (var i = 0; i < formArray.length; i++){
        returnArray[formArray[i]['name']] = formArray[i]['value'];
    }
    return returnArray;
}

function openModal(modalClass, message){
	$('#modal').removeClass('success error').addClass(modalClass).show().find('#modalMessage').html(message);
}

$(function(){
	jQuery.fn.serializeObject2Json=function() {
	  // https://stackoverflow.com/questions/1184624/convert-form-data-to-javascript-object-with-jquery
	  var json = {};
	  jQuery.map(jQuery(this).serializeArray(), function(n, i) {
		var _ = n.name.indexOf('[');
		if (_ > -1) {
		  var o = json;
		  _name = n.name.replace(/\]/gi, '').split('[');
		  for (var i=0, len=_name.length; i<len; i++) {
			if (i == len-1) {
			  if (o[_name[i]]) {
				if (typeof o[_name[i]] == 'string') {
				  o[_name[i]] = [o[_name[i]]];
				}
				o[_name[i]].push(n.value);
			  }
			  else o[_name[i]] = n.value || '';
			}
			else o = o[_name[i]] = o[_name[i]] || {};
		  }
		}
		else {
		  if (json[n.name] !== undefined) {
			if (!json[n.name].push) {
			  json[n.name] = [json[n.name]];
			}
			json[n.name].push(n.value || '');
		  }
		  else json[n.name] = n.value || '';      
		}
	  });
	  return JSON.stringify(json);
	};
	
		
	$.fn.selectRange = function(start, end) {
		if(!end) var end = start; 
		return this.each(function() {
			if (this.setSelectionRange) {
				this.focus();
				this.setSelectionRange(start, end);
			} else if (this.createTextRange) {
				var range = this.createTextRange();
				range.collapse(true);
				range.moveEnd('character', end);
				range.moveStart('character', start);
				range.select();
			}
		});
	};
	
	$('#searchform').submit(function(){
		if(!$('#subject').val()){
			return false;
		}
	});
	
	$('#modal').click(function(){
		$(this).hide();
	});
	
	$('#colorTheme').change(function(){
		const theme = $(this).val();
		$('#colorThemeLink').attr('href', 'css/themes/'+theme+'.css');
		$.cookie('colorTheme', theme, { expires: 3650, path: '/' });
	});
	
	$('#codeHighlightTheme').change(function(){
		const theme = $(this).val();
		$('#codeHighlightThemeLink').attr('href', 'css/hljs-styles/'+theme+'.min.css');
		$.cookie('codeHighlightTheme', theme, { expires: 3650, path: '/' });
	});
	
	highlightCodeBlocks();
	
});