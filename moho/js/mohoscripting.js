function setCookie(name, value, days) {
    var expires = "";
    if (days) {
        var date = new Date();
        date.setTime(date.getTime() + (days * 24 * 60 * 60 * 1000));
        expires = "; expires=" + date.toUTCString();
    }
    document.cookie = name + "=" + (value || "") + expires + "; path=/";
}

function initializeSettingDropdowns(){
    document.getElementById('timezone').addEventListener('change', function() {
        var selectedTimezone = this.value;
        setCookie('user_timezone', selectedTimezone, 3650);
        location.reload();
    });

    document.getElementById('color_theme').addEventListener('change', function() {
        var user_color_theme = this.value;
        setCookie('user_color_theme', user_color_theme, 3650);
        location.reload();
    });
}