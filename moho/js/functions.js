function selectText(element) {
    const range = document.createRange();
    const selection = window.getSelection();
    range.selectNodeContents(element);
    selection.removeAllRanges(); // Clear any existing selections
    selection.addRange(range);   // Select the text of the element
}

function copyText(element, event) {
    let text = element.textContent || element.innerText; // Get original text
    if(event && event.ctrlKey){
        text = text.split('(')[0]; // clear the parentheses
    }
    const html = element.innerHTML;
    const originalOnClick = element.onclick; // Store original onclick function
    const originalWidth = element.offsetWidth + "px"; // Preserve width

    // Set element width to avoid layout shift
    element.style.width = originalWidth;
    element.style.boxSizing = "border-box"; // Ensure padding & border are included
    element.style.whiteSpace = "nowrap"; // Prevent wrapping
    element.onclick = null; // Temporarily disable onclick

    navigator.clipboard.writeText(text)
        .then(() => {
            element.innerHTML = "Copied!";
            setTimeout(() => {
                element.innerHTML = html; // Restore original text
                element.style.width = ""; // Reset width
                element.style.boxSizing = ""; // Reset box-sizing
                element.style.whiteSpace = ""; // Reset white-space
                element.onclick = originalOnClick; // Restore onclick event
            }, 1000);
        })
        .catch(err => {
            console.error("Failed to copy:", err);
            element.onclick = originalOnClick; // Restore onclick in case of failure
        });
}

function initScrollLogic() {
    const menu = document.getElementById('sideNav');
    const storageKey = 'menuScrollPosition';

    const scrollPosition = localStorage.getItem(storageKey);
    if (scrollPosition) {
        menu.scrollTop = parseInt(scrollPosition, 10);
    }
    
    window.addEventListener('beforeunload', () => {
        localStorage.setItem(storageKey, menu.scrollTop);
    });
}

function highlightCodeBlocks(selector="body"){
    const element = document.querySelector(selector);

    const codeBlocks = element.querySelectorAll('pre code');
    codeBlocks.forEach(codeBlock => {
        hljs.highlightElement(codeBlock);
        
        const copyButton = document.createElement('button');
        copyButton.classList.add('code-copy-button');
        copyButton.innerHTML = 'Copy to Clipboard';
        copyButton.addEventListener('click', (evt) => {
            copyElementContents(codeBlock, evt.target);
        });
        codeBlock.parentNode.after(copyButton);

        const selectButton = document.createElement('button');
        selectButton.classList.add('code-select-button');
        selectButton.innerHTML = 'Select Code';
        selectButton.addEventListener('click', (evt) => {
            selectElementContents(codeBlock);
        });
        codeBlock.parentNode.after(selectButton);
    });
}

/*
function highlightSearchTerm() {
    highlightCodeBlocks('#code-modal');
    const term = window.__SEARCH_TERM__;
    const codeElement = document.querySelector("pre code");
    if (!codeElement || !term) return;

    // Escape special regex characters in the search term
    const escapedTerm = term.replace(/[-\/\\^$*+?.()|[\]{}]/g, '\\$&');
    const regex = new RegExp(`\\b${escapedTerm}\\b`, 'gi'); // Match whole word, case insensitive

    // Replace occurrences of the term with a span for custom highlighting
    codeElement.innerHTML = codeElement.innerHTML.replace(regex, `<span class="custom-highlight">$&</span>`);
    document.querySelector('.custom-highlight').scrollIntoView({ behavior: "smooth", block: "center" });
    // highlightCodeBlocks('#code-modal');
}
*/

function highlightSearchTerm() {
    try {
        highlightCodeBlocks('#code-modal');
        const term = window.__SEARCH_TERM__;
        const codeElement = document.querySelector("pre code");
        if (!codeElement || !term) return;

        const escapedTerm = term.replace(/[-\/\\^$*+?.()|[\]{}]/g, '\\$&');
        // const regex = new RegExp(`\\b${escapedTerm}\\b`, 'gi');
        // const regex = new RegExp(`(?<=[:\\.])\\b${escapedTerm}\\b`, 'g');
        const regex = new RegExp(`\\b${escapedTerm}\\b`, 'g');
        let firstHighlight = null;

        const walker = document.createTreeWalker(codeElement, NodeFilter.SHOW_TEXT, null, false);
        const textNodes = [];
        let node;
        while ((node = walker.nextNode())) textNodes.push(node);

        for (const textNode of textNodes) {
            const matches = [...textNode.textContent.matchAll(regex)];
            if (matches.length === 0) continue;

            const frag = document.createDocumentFragment();
            let lastIndex = 0;
            const text = textNode.textContent;

            matches.forEach(match => {
                const start = match.index;
                const end = start + match[0].length;

                // text before match
                if (start > lastIndex) frag.appendChild(document.createTextNode(text.slice(lastIndex, start)));

                // matched span
                const span = document.createElement('span');
                span.className = 'custom-highlight';
                span.textContent = text.slice(start, end);
                frag.appendChild(span);
                if (!firstHighlight) firstHighlight = span;

                lastIndex = end;
            });

            // remaining text
            if (lastIndex < text.length) frag.appendChild(document.createTextNode(text.slice(lastIndex)));

            // replace the old text node
            textNode.parentNode.replaceChild(frag, textNode);
        }

        // scroll to first match
        if (firstHighlight) {
            firstHighlight.scrollIntoView({ behavior: "smooth", block: "center" });
        }
    } catch (error) {
        console.error("Error executing highlightSearchTerm:", error);
    }
}


function selectScriptCode(){
    const codeElement = document.getElementById('scriptCode');
    selectElementContents(codeElement);
}



function selectElementContents(element) {
    const range = document.createRange();
    range.selectNodeContents(element);
    const selection = window.getSelection();
    selection.removeAllRanges();
    selection.addRange(range);
}

function copyElementContents(element, initiator) {
    const text = element.textContent || element.innerText; // Get code text
    navigator.clipboard.writeText(text)
        .then(() => {
            initiator.textContent = "Copied!"; // Change button text
            initiator.disabled = true; // Disable button temporarily
            
            setTimeout(() => {
                initiator.textContent = "Copy to Clipboard"; // Reset button text
                initiator.disabled = false; // Re-enable button
            }, 1500);
        })
        .catch(err => console.error("Failed to copy:", err));
}

// Init Edit Form - made as separate functions in case if in the future
// we'll need different functionality for different form:
function initModuleEditForm(){
    initHistoryRecordCheckbox();
}

function initPropertyEditForm(){
    initHistoryRecordCheckbox();
}

function initConstantEditForm(){
    initHistoryRecordCheckbox();
}

function initConstantDepartmentEditForm(){
    initHistoryRecordCheckbox();
}

function initClassEditForm(){
    initHistoryRecordCheckbox();
}

function initMethodEditForm(){
    initHistoryRecordCheckbox();
}

function initChannelCodeEditForm(){
    initHistoryRecordCheckbox();
}

function initTextBlockEditForm(){
    initHistoryRecordCheckbox();
}

function initSnippetEditForm(){
    initHistoryRecordCheckbox();
}

function initSnippetTagsEditForm(){
    initHistoryRecordCheckbox();
    const addTagButton = document.querySelector('.add-tag-button');
    addTagButton.addEventListener('click', () => {
        addTagField();
    });
}

function initMethodLinkEditForm(){
    initHistoryRecordCheckbox();
    const addRelatedMethodButton = document.querySelector('.add-related-method-button');
    addRelatedMethodButton.addEventListener('click', () => {
        addRelatedMethodField();
    });
}

function initHistoryRecordCheckbox(){
    document.getElementById('create_history_record').addEventListener('change', (evt)=>{
        document.getElementById('users_comment').disabled = !evt.target.checked;
    });
}
// end Init Edit Form

function addTagField(){
    const tagsDiv = document.querySelector('.tags-div');
    const tagInputDiv = document.createElement('div');
    tagInputDiv.classList.add('snippet-tag');
    const textInput = document.createElement('input');
    textInput.type = 'text';
    textInput.className = 'w-150';
    textInput.name = 'tags[]';
    textInput.setAttribute("list", "available-tags");
    textInput.required = true;
    tagInputDiv.appendChild(textInput);
    const removeButton = document.createElement("div");
    removeButton.className = "remove-button";
    removeButton.setAttribute("mx-remove", "true");
    removeButton.textContent = "🗙";
    tagInputDiv.appendChild(removeButton);
    tagsDiv.appendChild(tagInputDiv);
}

function addRelatedMethodField(){
    const relatedMethodsDiv = document.querySelector('.related-methods-div');
    const relatedMethodInputDiv = document.createElement('div');
    relatedMethodInputDiv.classList.add('related-method');
    const textInput = document.createElement('input');
    textInput.type = 'text';
    textInput.className = 'w-300';
    textInput.name = 'related_method_names[]';
    textInput.setAttribute("list", "available-methods");
    textInput.required = true;
    relatedMethodInputDiv.appendChild(textInput);
    relatedMethodInputDiv.appendChild(document.createTextNode(" "));
    const hiddenInput = document.createElement('input');
    hiddenInput.type = 'hidden';
    hiddenInput.name = 'related_method_ids[]';
    relatedMethodInputDiv.appendChild(hiddenInput);
    const mutualCheckboxLabel = document.createElement('label');
    mutualCheckboxLabel.classList.add('inline');
    const mutualCheckbox = document.createElement('input');
    mutualCheckbox.type = 'checkbox';
    mutualCheckbox.name = 'related_method_mutual_ids[]';
    mutualCheckbox.checked = true;
    const mutualCheckboxSpan = document.createElement('span');
    mutualCheckboxSpan.innerHTML = 'Mutual';
    mutualCheckboxSpan.classList.add('checkbox-label-span');
    mutualCheckboxSpan.classList.add('color-inherit');
    mutualCheckboxLabel.appendChild(mutualCheckbox);
    mutualCheckboxLabel.appendChild(document.createTextNode(" "));
    mutualCheckboxLabel.appendChild(mutualCheckboxSpan);
    mutualCheckboxLabel.appendChild(document.createTextNode(" "));
    relatedMethodInputDiv.appendChild(mutualCheckboxLabel);
    const removeButton = document.createElement("div");
    removeButton.className = "remove-button";
    removeButton.setAttribute("mx-remove", "true");
    removeButton.textContent = "🗙";
    relatedMethodInputDiv.appendChild(removeButton);
    relatedMethodsDiv.appendChild(relatedMethodInputDiv);
    textInput.addEventListener('change', function(){
        const dataList = document.getElementById('available-methods');
        const options = dataList.querySelectorAll('option');
        options.forEach(option => {
            const html = option.innerHTML;
            if(html === textInput.value){
                hiddenInput.value = option.getAttribute('data-method-id');
                mutualCheckbox.value = option.getAttribute('data-method-id');
            }
            return;
        });
    });
}


function initCollapsibleElements(){
    const collapsibles = document.querySelectorAll('.collapsible');
    collapsibles.forEach(collapsible => {
        const heading = collapsible.querySelector('.collapsible-heading');
        const body = collapsible.querySelector('.collapsible-body');
        heading.addEventListener("click", function() {
            this.classList.toggle("active");
            if (body.style.maxHeight){
            body.style.maxHeight = null;
            } else {
            body.style.maxHeight = body.scrollHeight + "px";
            }
        });
    });
}