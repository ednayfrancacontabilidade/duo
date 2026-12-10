//*******************************
//********** GENERAL ************
//*******************************

(function(window) {
    const SZC = {};

    SZC.randomString = function(len=32){
        const chars = '23456789abcdefghjkmnpqrstuvwxyzABCDEFGHJKLMNPQRSTUVWXYZ';
        let result = '';
        for(let i = 0; i < len; i++){
            const randomIndex = Math.floor(Math.random() * chars.length);
            result += chars.charAt(randomIndex);
        }
        return result;
    }

    SZC.newElement = function(tagName, html=null, attrs={}){
        let element = document.createElement(tagName);
        if(html) element.innerHTML = html;
        for (const [key, value] of Object.entries(attrs)) {
            element.setAttribute(key, value);
        }
        return element;
    }

    SZC.newEmptyDiv = function(attrs){
        return this.newElement('div', null, attrs);
    }

    SZC.newP = function(text, attrs){
        return this.newElement('p', text, attrs);
    }

    SZC.newSpan = function(text, attrs){
        return this.newElement('span', text, attrs);
    }

    SZC.newInput = function(name, attrs){
        let result = this.newElement('input', null, attrs);
        result.setAttribute('name', name);
        return result;
    }

    SZC.newSelect = function(name, options, selectedOption=null, attrs={}){
        let select = this.newElement('select', null, attrs);
        select.setAttribute('name', name);
        for (const [key, value] of Object.entries(options)) {
            const option = this.newElement('option', value, {value: key});
            select.appendChild(option);
        }
        if(selectedOption) select.value = selectedOption;
        return select;
    }


    window.SZC = SZC;
})(window);
  



//*******************************
//******** APP SPECIFIC *********
//*******************************
function createXButton(){
    let xButton = SZC.newElement('button', '&#x1F5D9;', {type: 'button', class: 'remove-button'});
    xButton.onclick = function(){removeXButtonDiv(xButton)};
    return xButton;
}

function removeXButtonDiv(xButton){
    const parentDiv = xButton.parentElement;
    const grandParent = parentDiv.parentElement;
    grandParent.removeChild(parentDiv);
}

function newCoauthorComponent(){
    const rnd = SZC.randomString();
    const coauthorDiv = SZC.newEmptyDiv({class: 'coauthor-input-div'});
    const checkResult = SZC.newElement('div', '&nbsp;', {class: 'secret-code-check-result'});
    const secretCodeInput = SZC.newInput('coauthors['+rnd+']', {type: 'text', class: 'coauthor-input required', required: true, placeholder: 'User\'s Secret Code', autocomplete: 'off'});
    const checkButton = SZC.newElement('button', 'Check', {type: 'button', class: 'user-secret-check-button'});
    const canEditCheckbox = SZC.newInput('coauthors_can_edit['+rnd+']', {type: 'checkbox', checked: true, value: 1});
    const canEditLabel = SZC.newElement('label', 'Can Edit', {class: 'can-edit-label'});
    canEditLabel.prepend(canEditCheckbox);
    checkButton.onclick = function(){
        const code = secretCodeInput.value;
        const csrf_token = document.querySelector('input[name="csrf_token"]').value;
        if(code != ''){
            checkResult.innerHTML = '&nbsp;';
            // Create a FormData object to hold the POST data
            const formData = new FormData();
            formData.append('code', code);
            formData.append('csrf_token', csrf_token);
            fetch('users/check_secret_code', {
                method: 'POST',
                body: formData 
            })
            .then(response => {
                if (!response.ok) {
                    return response.json().then(errorData => {
                        throw new Error(errorData.response || 'Unknown error');
                    });
                }
                return response.json();
            })
            .then(data => {
                if (data.username) {
                    checkResult.innerHTML = '<span class="success">' + data.username + '</span>';
                }
            })
            .catch((error) => {
                console.log('Fetch Error:', error);
                checkResult.innerHTML = '<span class="failure">' + error.message + '</span>';
            });
        }
    };
    const removeButton = createXButton();
    coauthorDiv.append(checkResult, secretCodeInput, checkButton, canEditLabel, removeButton);
    return coauthorDiv;
}

function newLinkedScriptComponent(){ 
    const rnd = SZC.randomString();
    const linkedScriptDiv = SZC.newEmptyDiv({class: 'linked-script-div'});
    const span = SZC.newElement('span', 'This script ');
    const options = {
        "0-1": 'depends on',
        "1-0": 'is required for',
        "0-2": 'can be used with',
        "2-0": 'is optional for',
        "1-1": 'is mutually dependent with',
        "2-2": 'is mutually optional with',
        "2-1": 'depends on and is optional for',
        "1-2": 'is required for and can be used with'
    };
    const select = SZC.newSelect('linked_script_relations[' + rnd + ']', options, null, {class: 'w-250'});
    const searchInput = SZC.newInput('linked_script_search[' + rnd + ']', {type: 'text', class: 'w-250', list: 'available-scripts'});
    const hiddenInput = SZC.newInput('linked_script_body_ids[' + rnd + ']', {type: 'hidden'});
    const removeButton = createXButton();
    linkedScriptDiv.append(span, select, ' ', searchInput, hiddenInput, ' ', removeButton);
    searchInput.addEventListener('change', function(){
        const dataList = document.getElementById('available-scripts');
        const options = dataList.querySelectorAll('option');
        options.forEach(option => {
            const html = option.innerHTML;
            if(html === searchInput.value){
                hiddenInput.value = option.getAttribute('data-body-id');
            }
            return;
        });
    });
    return linkedScriptDiv;
}

function newUploadScriptResourcesComponent(){
    const rnd = SZC.randomString();
    const fieldset = SZC.newElement('fieldset', null, {class: 'dropzone script-resources-dropzone'});
    const legend = SZC.newElement('legend', 'New Subfolder:');
    const p = SZC.newP('Drag & drop or select files (multiple files allowed)');
    const p2 = SZC.newP('Supported formats: .jpg, .png, .lua, .txt, .dat');
    const label = SZC.newElement('label', 'Subfolder:', {class: 'required'});
    const span = SZC.newSpan('ScriptResources/');
    const input = SZC.newInput('script_resources_subfolders[' + rnd + ']', {type: 'text', class: 'w-300', required: true});
    input.addEventListener("input", function() {
        // Remove any whitespace or slashes
        this.value = this.value.replace(/[\s\/]/g, "");
    });
    const filenameInput = document.getElementById('filename');
    if(filenameInput) input.value = filenameInput.value;
    const label2 = SZC.newElement('label', 'Resource Files', {class: 'required'});
    const fileInput = SZC.newInput('script_resource_files[' + rnd + '][]', {type: 'file', multiple: true, required: true});
    const statusDiv = SZC.newEmptyDiv({class: 'script-resources-status'});
    const removeButton = createXButton();
    fieldset.append(legend, p, p2, label, span, input, label2, fileInput, statusDiv, removeButton);
    initializeDropzone(fieldset);
    fieldset.addEventListener('drop', handleScriptResourceFilesDrop, false);
    return fieldset;
}




