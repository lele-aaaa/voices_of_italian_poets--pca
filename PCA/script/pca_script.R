# General script to run a PCA (from a .tsv database)

# Loading libraries

library(readr)
library(corrr)
library(ggcorrplot)
library(FactoMineR)
library(factoextra)
library(RColorBrewer)

# Reading and adjusting the dataset

data <- read_tsv("/home/uunii/Desktop/ssst_year_1/phonetical_analysis/thesis/complete_analysis/full_table.tsv")
	# Loads dataset
print(head(data))
	# Shows dataset
num_data <- data[,4:40]
	# Selects columns from 4 to 40
print(head(num_data))
	# Shows
norm_data <- scale(num_data)
	# Normalizes each column with respect to its standard deviation
print(head(norm_data))
	# Shows

# Constructing correlation matrix

corr_matrix <- cor(norm_data)
	# Constructs correlation matrix
png("/home/uunii/Desktop/ssst_year_1/phonetical_analysis/thesis/PCA/output/correlation_matrix.png", res = 150, width = 1500, height = 1500, pointsize = 25)
	# Will output what follows to .png file
print(ggcorrplot(corr_matrix, title = "Correlation matrix of extracted indexes", show.legend = TRUE, legend.title = "Correlation coefficient", palette = "RdBu", tl.cex = 7, tl.srt = 90, lab = TRUE, digits = 1, leading.zero = FALSE, coord.fixed = TRUE, hc.order = TRUE, hc.rect = 2))
	# Plots the correlation matrix with sexy colored squares
	# Orders it in a pleasant way
dev.off()
	# Stops outputting to .png file

# Applying PCA

data.pca <- prcomp(norm_data)
	# Applies PCA
	# An alternative to prcomp() is princomp(), no real difference with proper dataset
print(summary(data.pca))
	# Outputs the resulting principal components
print(data.pca$rotation[,1:12])
	# Shows contribution of every variable to the first 12 components
	# When using princomp() it needs data.pca$loadings instead

# Visualizing data

png("/home/uunii/Desktop/ssst_year_1/phonetical_analysis/thesis/PCA/output/scree_plot.png", res = 150, width = 1500, height = 1500, pointsize = 25)
print(fviz_eig(data.pca, ncp = 37, addlabels = TRUE, labels = TRUE, title = "Amount of variance represented by each component"))
	# Scree plot of how much data is represented by each principal component
	# Guess what this does
dev.off()

png("/home/uunii/Desktop/ssst_year_1/phonetical_analysis/thesis/PCA/output/vectors.png", res = 150, width = 1500, height = 1500, pointsize = 25)
print(fviz_pca_var(data.pca, repel = TRUE, title = "Representation of variables in a 2-D space"))
	# 2-D graph of every variable in a space using the first two principal components as bases
	# Colours each variable, don't leave it black it looks hideous
dev.off()

png("/home/uunii/Desktop/ssst_year_1/phonetical_analysis/thesis/PCA/output/representation_60.png", res = 150, width = 1500, height = 1500, pointsize = 25)
print(fviz_cos2(data.pca, choice = "var", axes = 1:6, sort.val = "desc", xtickslab.rt = 90, title = "Quality of representation of each variable by the first 6 components"))
	# Scree plot of how much every variable is represented by principal components (CUMULATIVE)
	# Visualizes variables
	# Interval of principal components to analize
dev.off()

png("/home/uunii/Desktop/ssst_year_1/phonetical_analysis/thesis/PCA/output/representation_80.png", res = 150, width = 1500, height = 1500, pointsize = 25)
print(fviz_cos2(data.pca, choice = "var", axes = 1:12, sort.val = "desc", xtickslab.rt = 90, title = "Quality of representation of each variable by the first 12 components"))
	# Scree plot of how much every variable is represented by principal components (CUMULATIVE)
	# Visualizes variables
	# Interval of principal components to analize
dev.off()

png("/home/uunii/Desktop/ssst_year_1/phonetical_analysis/thesis/PCA/output/vectors_coloured.png", res = 150, width = 1500, height = 1500, pointsize = 25)
print(fviz_pca_var(data.pca, col.var = "cos2", repel = TRUE, gradient.cols = "YlGn", title = "Representation of variables in a 2-D space"))
	# Mixes the two, the second being added as a colours gradient over the first
	# Lowest is black
	# Middle is orange
	# Highest is green
	# No clue what this does either
dev.off()
