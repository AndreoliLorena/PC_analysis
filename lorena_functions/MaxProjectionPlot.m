function MaxProjectionPlot(AnimalID_SessionType,MaxProjFilePath,props_Traces_CSV_FilePath,PC_list)
%UNTITLED5 Summary of this function goes here
%   Detailed explanation goes here
t = Tiff(MaxProjFilePath,'r');
imageData = read(t);
imshow(imageData);
title(append('MaxProjection: ',AnimalID_SessionType))
imcontrast
hold on
%%
Table_props_Traces = readtable(props_Traces_CSV_FilePath);
cells_ID=Table_props_Traces.Name;

number_of_PC=length(PC_list);
for i=1:number_of_PC
    idx = find(ismember(cells_ID, PC_list{i}));
    CentroidX=Table_props_Traces.CentroidX(idx);
    CentroidY=Table_props_Traces.CentroidY(idx);
    plot(CentroidX,CentroidY,'.','MarkerSize',30)

    txt = PC_list{i};
    text(CentroidX,CentroidY,txt,'Color','white')

end
end