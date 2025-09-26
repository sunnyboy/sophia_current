// This is a manifest file that'll be compiled into application.js, which will include all the files
// listed below.
//
// Any JavaScript/Coffee file within this directory, lib/assets/javascripts, vendor/assets/javascripts,
// or vendor/assets/javascripts of plugins, if any, can be referenced here using a relative path.
//
// It's not advisable to add code directly here, but if you do, it'll appear at the bottom of the
// the compiled file.
//
// WARNING: THE FIRST BLANK LINE MARKS THE END OF WHAT'S TO BE PROCESSED, ANY BLANK LINE SHOULD
// GO AFTER THE REQUIRES BELOW.
//
//= require jquery
//= require jquery_ujs
//= require jquery-ui-1.10.4.custom
//= require bootstrap
//= require wice_grid
//= require jquery.ui.datepicker.locales
//= require jquery.tagsinput
//= require bootstrap_combobox
//= require jquery_nested_form
//= require toggles
//= require dropzone
//= require autoloading_thumbnails.js.coffee
//= require underscore
//= require dropzone
//= require jquery-ui-timepicker-addon
//= require zeroclipboard
//= require parse_money
//= require keyboard
//= require_tree .


// observer_field
(function( $ ){
  jQuery.fn.observe_field = function(frequency, callback) {

    frequency = frequency * 1000; // translate to milliseconds

    return this.each(function(){
      var $this = $(this);
      var prev = $this.val();

      var check = function() {
        var val = $this.val();
        if(prev != val){
          prev = val;
          $this.map(callback); // invokes the callback on $this
        }
      };

      var reset = function() {
        if(ti){
          clearInterval(ti);
          ti = setInterval(check, frequency);
        }
      };

      check();
      var ti = setInterval(check, frequency); // invoke check periodically

      // reset counter after user interaction
      $this.bind('keyup click mousemove', reset); //mousemove is for selects
    });

  };

})( jQuery );

navigator.sayswho = (function(){
    var ua = navigator.userAgent, tem,
    M= ua.match(/(opera|chrome|safari|firefox|msie|trident(?=\/))\/?\s*([\d\.]+)/i) || [];
    if(/trident/i.test(M[1])){
        tem=  /\brv[ :]+(\d+(\.\d+)?)/g.exec(ua) || [];
        return 'IE '+(tem[1] || '');
    }
    M= M[2]? [M[1], M[2]]:[navigator.appName, navigator.appVersion, '-?'];
    if((tem= ua.match(/version\/([\.\d]+)/i))!= null) M[2]= tem[1];
    return M.join(' ');
})();

isValidEmail = function(string){
  var re = /^(([^<>()[\]\\.,;:\s@\"]+(\.[^<>()[\]\\.,;:\s@\"]+)*)|(\".+\"))@((\[[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\])|(([a-zA-Z\-0-9]+\.)+[a-zA-Z]{2,}))$/;
  return re.test(string);
}

function getURLParameter(name) {
  return decodeURIComponent((new RegExp('[?|&]' + name + '=' + '([^&;]+?)(&|#|;|$)').exec(location.search)||[,""])[1].replace(/\+/g, '%20'))||null;
}

// Resize iframe height

jQuery(function(){
  var selectorForIframes = 'iframe.resize-to-max-height',
      iframes = $(selectorForIframes);

  var pageY = function (elem) {
    return elem.offsetParent ? (elem.offsetTop + pageY(elem.offsetParent)) : elem.offsetTop;
  }

  if (iframes.length){

    var resizeAllIframes = function(){
      var buffer = 20,
          height = document.documentElement.clientHeight,
          iframeHeight;

      iframes.each(function(idx, iframe){
        iframeHeight = height - (pageY(iframe) + buffer);
        iframeHeight = (iframeHeight < 0) ? 0 : iframeHeight;

        $(iframe).css({'height': iframeHeight + 'px'});
      });
    }

    window.onresize = resizeAllIframes;

    resizeAllIframes();
  }
});


