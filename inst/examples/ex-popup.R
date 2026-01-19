library(ggplot2)
library(ggiraph)
library(ggiraphExtra)

# ==============================================================================
# Module 2: Data Preparation and Plotting (The Plotter)
# ==============================================================================

# 1. Prepare data
set.seed(123)
n_cells <- 30
df <- data.frame(
  id = as.character(1:n_cells), # Ensure ID is character type
  x = runif(n_cells, 1, 10),
  y = runif(n_cells, 1, 10),
  info = character(n_cells)
)

cell_types <- c("T_Cell", "B_Cell", "NK_Cell", "Macrophage", "Dendritic_Cell")
cell_colors_map <- c("T_Cell"="#E64B35", "B_Cell"="#4DBBD5", "NK_Cell"="#00A087", "Macrophage"="#3C5488", "Dendritic_Cell"="#F39B7F")

# Fill data
for (i in 1:n_cells) {
  cell_type <- sample(cell_types, 1)
  df$type[i] <- cell_type
  
  border_color <- cell_colors_map[cell_type]
  diameter <- round(runif(1, 10, 25), 1)
  expression <- round(runif(1, 50, 95), 1)
  activity <- round(runif(1, 0.3, 0.9), 2)
  
  # Construct rich text content
  df$info[i] <- sprintf(
    "<div style='border-left: 4px solid %s; padding-left: 12px;'><b>Cell #%d</b><br>🧬 <b>Type:</b> %s<br>📏 <b>Diameter:</b> %s μm<br>📊 <b>Expression:</b> %s%%<br>⚡ <b>Activity:</b> %s<br><br><a href='https://en.wikipedia.org/wiki/%s' target='_blank' style='color:#007bff;text-decoration:none;border-bottom:1px dashed #007bff;'>Learn More →</a></div>",
    border_color, i, cell_type, diameter, expression, activity, gsub(" ", "_", cell_type)
  )
  
  # Construct simple Tooltip (hover display)
  df$tooltip[i] <- paste0(cell_type, " #", i)
}

# 2. ggplot2 plotting
# Key point: aes(data_id = id) must be set, this is the ID connecting to JS
p <- ggplot(df, aes(x = x, y = y, color = type)) +
  geom_point_interactive(
    aes(
      data_id = id, 
      tooltip = tooltip # Simple hover tooltip
    ), 
    size = 6, 
    alpha = 0.8
  ) +
  scale_color_manual(values = cell_colors_map) +
  labs(
    title = "Cell Collection Overview (Click for details)", 
    subtitle = paste0("Total ", n_cells, " cells"),
    x = "X Position", 
    y = "Y Position"
  ) +
  theme_minimal(base_size = 14) +
  theme(
    plot.title = element_text(face = "bold", hjust = 0.5),
    plot.subtitle = element_text(hjust = 0.5, color = "grey50"),
    panel.border = element_rect(color = "grey90", fill = NA),
    legend.position = "right"
  )


# ==============================================================================
# Module 3: Rendering and Assembly (The Assembler)
# ==============================================================================

# 1. Create girafe object
g <- girafe(
  ggobj = p,
  width_svg = 8,
  height_svg = 6,
  options = list(
    opts_selection(type = "none"), # Disable default selection style
    opts_hover(css = "fill-opacity:1; stroke:black; stroke-width:2px; cursor:pointer;"), # Hover style
    opts_tooltip(offx = 20, offy = -10) # Default tooltip position
  )
)

# 2. Inject click popup logic
# Convert info column in data frame to named vector (ID -> Content)
content_map <- setNames(df$info, df$id)

g_final <- add_richtext_popup(g, content_map)

# 3. Output final result
print(g_final)
