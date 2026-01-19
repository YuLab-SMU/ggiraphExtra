# ggiraphExtra

**Extra Interactive Features for 'ggiraph'**

`ggiraphExtra` extends the capabilities of the [ggiraph](https://davidgohel.github.io/ggiraph/) package by providing additional interactive features through custom JavaScript injection.

The primary feature currently implemented is **Rich Text Popups**, which allows you to display detailed, HTML-styled information windows when clicking on data points in a `ggiraph` plot.

## Installation

You can install the development version of `ggiraphExtra` using:

```r
# If you are in the project directory
devtools::install("YuLab-SMU/ggiraphExtra")
```

## Features

### Rich Text Popups (`add_richtext_popup`)

Unlike standard tooltips that appear on hover, rich text popups:
*   Trigger on **click**.
*   Support full **HTML content** (images, links, tables, CSS styling).
*   Stay open until closed or clicking elsewhere, allowing users to interact with the content (e.g., click links).
*   Have a polished, modern UI with animations and smart positioning.

## Usage

Here is a quick example of how to add rich text popups to a `ggiraph` object.

```r
library(ggplot2)
library(ggiraph)
library(ggiraphExtra)

# 1. Prepare Data
set.seed(42)
df <- data.frame(
  id = as.character(1:10),
  x = runif(10),
  y = runif(10),
  group = sample(c("Type A", "Type B"), 10, replace = TRUE)
)

# Create rich HTML content for each point
df$html_content <- sprintf(
  "<div style='padding: 8px;'>
     <h3>Data Point #%s</h3>
     <p><b>Group:</b> %s</p>
     <p><b>Coordinates:</b> (%.2f, %.2f)</p>
     <a href='https://en.wikipedia.org/wiki/Data_visualization' target='_blank'>Learn more</a>
   </div>",
  df$id, df$group, df$x, df$y
)

# 2. Create the ggplot
# IMPORTANT: You must map 'data_id' in aes() for interactivity to work
p <- ggplot(df, aes(x = x, y = y, color = group)) +
  geom_point_interactive(
    aes(data_id = id, tooltip = paste("Click me:", id)), 
    size = 5
  ) +
  theme_minimal() +
  labs(title = "Click on points to see rich popups")

# 3. Create the base girafe object
g <- girafe(ggobj = p)

# 4. Inject the popup functionality
# Create a named vector mapping data_ids to HTML content
content_map <- setNames(df$html_content, df$id)

g_interactive <- add_richtext_popup(g, content_map)

# 5. Render
print(g_interactive)
```

## Details

The `add_richtext_popup(gg_obj, content_map)` function takes two arguments:
*   `gg_obj`: A `girafe` object created by `ggiraph::girafe()`.
*   `content_map`: A named list or vector. The **names** must match the `data_id` values used in your plot aesthetics, and the **values** are the HTML strings you want to display.

## License

Artistic-2.0
