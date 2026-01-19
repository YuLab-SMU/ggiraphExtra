#' Generate JS code for popup interaction
#' 
#' @param content_map A named list or vector where names correspond to data_id in the plot and values are HTML content.
#' @importFrom jsonlite toJSON
#' @noRd
generate_popup_js <- function(content_map) {
  content_json <- jsonlite::toJSON(as.list(content_map), auto_unbox = TRUE)
  
  js_template <- sprintf("
    function(el, x) {
      var contentMap = %s;

      // 1. Inject styles (ensure injected only once)
      if (!document.getElementById('popup-style')) {
        var style = document.createElement('style');
        style.id = 'popup-style';
        style.innerHTML = `
          @keyframes fadeIn { from { opacity: 0; transform: translateY(-10px); } to { opacity: 1; transform: translateY(0); } }
          .custom-popup {
            position: absolute; width: 320px; padding: 16px;
            background: linear-gradient(135deg, #ffffff 0%%, #f8f9fa 100%%);
            border: 1px solid #e9ecef; border-radius: 12px;
            box-shadow: 0 10px 40px rgba(0,0,0,0.15), 0 4px 12px rgba(0,0,0,0.1);
            display: none; z-index: 9999;
            font-family: system-ui, -apple-system, sans-serif;
            text-align: left;
          }
          .popup-close-btn {
            position: absolute; top: 8px; right: 12px; width: 28px; height: 28px;
            border: none; background: transparent; font-size: 24px; color: #6c757d;
            cursor: pointer; border-radius: 50%%; line-height: 1; padding: 0;
            transition: all 0.2s ease;
          }
          .popup-close-btn:hover { background: #f1f3f5; color: #212529; }
        `;
        document.head.appendChild(style);
      }

      // 2. Create popup container
      var popup = document.getElementById('custom-popup-container');
      if (!popup) {
        popup = document.createElement('div');
        popup.id = 'custom-popup-container';
        popup.className = 'custom-popup';
        document.body.appendChild(popup);
        
        // Close on click outside
        document.addEventListener('click', function(event) {
          if (popup.style.display === 'block') {
            var rect = popup.getBoundingClientRect();
            var isInPopup = (
              event.clientX >= rect.left && event.clientX <= rect.right &&
              event.clientY >= rect.top && event.clientY <= rect.bottom
            );
            // Check if clicked on data point (compatible with SVG structure)
            var target = event.target;
            var isDataPoint = target.getAttribute('data-id') || (target.parentNode && target.parentNode.getAttribute && target.parentNode.getAttribute('data-id'));
            
            if (!isInPopup && !isDataPoint) {
              popup.style.display = 'none';
            }
          }
        });
      }

      // 3. Helper function to show popup
      function showPopup(id, element) {
        var content = contentMap[id];
        if (!content) return;

        // Fill content
        popup.innerHTML = '<button class=\"popup-close-btn\" onclick=\"document.getElementById(\\'custom-popup-container\\').style.display=\\'none\\'; event.stopPropagation();\">&times;</button>' +
                          '<div style=\"margin-top: 12px; font-size: 14px; line-height: 1.6; color: #212529;\">' + content + '</div>';
        
        // Calculate position
        var bbox = element.getBoundingClientRect();
        var scrollX = window.scrollX || window.pageXOffset;
        var scrollY = window.scrollY || window.pageYOffset;
        
        var left = bbox.left + scrollX + bbox.width / 2 - 160; 
        var top = bbox.top + scrollY - bbox.height - 15;
        
        // Smart positioning
        if (left < 10) left = 10;
        if (left + 320 > window.innerWidth) left = window.innerWidth - 330;
        if (top < 10) top = bbox.bottom + scrollY + 10;
        
        popup.style.left = left + 'px';
        popup.style.top = top + 'px';
        popup.style.display = 'block';
        popup.style.animation = 'fadeIn 0.3s ease';
      }

      // 4. Bind click events
      // Delay binding to ensure DOM is rendered
      setTimeout(function() {
        // Select all elements with data-id
        var elements = d3.select(el).selectAll('*[data-id]');
        
        // Explicitly set cursor to pointer
        elements.style('cursor', 'pointer');
        
        elements.on('click', function(a, b) {
          // Compatible with D3 v6+ (event, d) and D3 v5- (d, i) + d3.event
          var event = (a && a.type) ? a : d3.event; 
          if (!event && window.event) event = window.event;
          
          if (event) event.stopPropagation();
          
          var id = this.getAttribute('data-id');
          if (contentMap[id]) {
            showPopup(id, this);
          }
        });
      }, 200); 
    }
  ", content_json)
  
  return(js_template)
}

#' Add rich text popup functionality to a ggiraph object
#'
#' @param gg_obj A girafe object.
#' @param content_map A named list or vector, where names correspond to data_id in the plot, and values are HTML content.
#'
#' @importFrom htmlwidgets onRender
#' @import ggiraph
#' @export
add_richtext_popup <- function(gg_obj, content_map) {
  if (!inherits(gg_obj, "girafe")) stop("gg_obj must be a girafe object")
  js_code <- generate_popup_js(content_map)
  htmlwidgets::onRender(gg_obj, js_code)
}
