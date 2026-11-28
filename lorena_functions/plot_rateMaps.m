function plot_rateMaps(animalID,session,class_cell,type_of_cell,type_of_trajectory)
%This function plots Place Fields making 5x7 subplots
%   This function plots Place Fields making 5x7 subplots,
% all you need is to give the class_cell from get_SpatInfo 
% and the type of cell (either 'PC' or 'Non PC')

%%
number_of_cells=sum(strcmp(class_cell, type_of_cell),'all');
[~,column]=find(strcmp(class_cell, type_of_cell));
cell_ID_list=class_cell(1,column(:));
cell_rateMap_list=class_cell(3,column(:));
total_fig=ceil(number_of_cells/35);

for num_fig=1:total_fig
    figure;
    set(gcf, 'Color', 'w');
    %colorbar;axis ij;
    t = tiledlayout(5,7);
    t.TileSpacing = 'compact';
    t.Padding = 'compact';
    for num_plot=1:35
        num_PC=num_plot+(35*(num_fig-1));
        if num_PC<= number_of_cells
            nexttile
            pcolor(cell_rateMap_list{num_PC});colorbar
            title(cell_ID_list{num_PC})
            colorbar;axis ij;
        end
    end
    
    if strcmp(type_of_cell, 'PC')
        sgtitle(append(animalID,' ',session,'- Place Cells Rate Map for ',type_of_trajectory), 'FontSize', 20);
    elseif strcmp(type_of_cell, 'Non PC')
        sgtitle(append(animalID,' ',session,'- Non Place Cells Rate Map for ',type_of_trajectory), 'FontSize', 20);
    end
    
    
end




end