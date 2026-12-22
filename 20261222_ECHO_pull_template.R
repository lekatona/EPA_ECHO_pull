### Template for Enforcement and Compilation History Online (ECHO) 
###   data pull using the package 'echor'
### Note: While creating this template, nearly every function threw an error
###   at least once! You will receive an error message with a brief explanation
###   (e.g., 429 error: Too many requests. Please wait.) Be patient and try again later!

### select packages
packages <- c("tidyverse","here", "knitr", "kableExtra", 
              "scales", "quarto", "tinytex", "googlesheet4",
              "sf", "ggspatial", "ggmap", "ggrepel", "prettymapr", "tidyterra",
              "maptiles", "EnvStats", "echor")

### quietly load packages
invisible(lapply(packages, require, character.only = TRUE, quietly = TRUE))

### Obtain metadata 
###   1. Variable names and descriptions for parameters in NPDES permits
permit_meta <- echoSDWGetMeta() ### No results; function not functioning currently! 

###   2. Variable names and descriptions for parameters in facility queries
facility_meta <- echoWaterGetMeta()

###   3. Parameter codes
#p_codes <- echoWaterGetParams(term = "flow", verbose = T) ### Server error - not working when tried! :(
p_codes <- echoWaterGetParams(term = "flow, discharge", verbose = T)

### Facility data
###   1. Permitted facility lookup; use p_co = "" to search a county and p_st = "" to search a state
facility_info <- echoSDWGetSystems(p_st = "CO", p_co = "Gunnison")

### 2. Specific facility information; can export as data frame or shapefile!
###     This is useful for finding all facilities within a bounding box area
###    Use output = "df" for a data frame; output = "sf" for a shapefile
###    Use decimal degrees for the latitude and longitude of your bounds
facilities_bound <- echoWaterGetFacilityInfo(
                            p_c2lon = '-107.157046',
                            p_c1lon = '-106.900970', 
                            p_c2lat = '38.932362',
                            p_c1lat = '38.801989',
                            output = "df")

facilities_bound_sf <- echoWaterGetFacilityInfo(
  p_c2lon = '-107.157046', ### c1 = minimum lat or long; c2 = maximum lat or long
  p_c1lon = '-106.900970', 
  p_c2lat = '38.932362',
  p_c1lat = '38.801989',
  output = "sf")

### Notes:
###  - There are a ton of customization options for echoWaterGetFacilityInfo()
###  - a potentially useful option is to pull by HUC using 'p_huc'. Can query 
###     multiple HUCs of the same resolution (e.g., HUC 8) as p_huc = c("14020001", "14020002")

facilities_bound_huc = echoWaterGetFacilityInfo(
  p_huc = c("14020001 ", "14020002", "14020004"), 
  output = "df"
)

### map the facilities
facilities_bound_sf|>
  ggplot()+
  annotation_map_tile(zoomin = -1, progress = "none")+ 
  ### zoomin negative values are closer to Earth, positive are farther away; 
  ###    -1 is a good starting point, but adjust accordingly! 
  geom_sf(inherit.aes = F, shape = 21, color = "cyan4", fill = "cyan3", size = 2.5, alpha = 0.75)+
  geom_label_repel(data = facilities_bound_sf, 
                   aes(label = SourceID, geometry = geometry),
                   stat = "sf_coordinates", 
                   point.padding = 0.5, min.segment.length = 0.1,
                   size = 2, color = "black")+
  labs(x = "Longitude", y = "Latitude",
       title = "",
       caption = "Source: EPA ECHO database")


### Example: get facility data from single facility for single parameter
###   p_id = NPDES permit (in this example, Mount Emmons Mining Company WTF)
###   parameter_code - can be vector of multiple, single value (50050 is flow),
###     or removed for all available parameters
flow_data <- echoGetEffluent(p_id = "COR040284", parameter_code = '50050')

### pull all data:
all_data <- echoGetEffluent(p_id = "COR040284")




