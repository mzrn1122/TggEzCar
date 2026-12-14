$(document).ready(function () {
    // Sidebar toggle
    $('#sidebarCollapse').on('click', function () {
        $('#sidebar').toggleClass('active');
    });

    // Initialize tooltips
    var tooltipTriggerList = [].slice.call(document.querySelectorAll('[data-bs-toggle="tooltip"]'))
    var tooltipList = tooltipTriggerList.map(function (tooltipTriggerEl) {
        return new bootstrap.Tooltip(tooltipTriggerEl)
    });

    // Initialize popovers
    var popoverTriggerList = [].slice.call(document.querySelectorAll('[data-bs-toggle="popover"]'))
    var popoverList = popoverTriggerList.map(function (popoverTriggerEl) {
        return new bootstrap.Popover(popoverTriggerEl)
    });

    // Handle dropdown menus
    $('.dropdown-toggle').dropdown();

    // Handle sidebar submenu toggles
    $('.collapse').on('show.bs.collapse', function () {
        $(this).prev().find('.fa-chevron-down').addClass('rotate-180');
    }).on('hide.bs.collapse', function () {
        $(this).prev().find('.fa-chevron-down').removeClass('rotate-180');
    });
}); 