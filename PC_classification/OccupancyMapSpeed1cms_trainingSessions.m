function [OccuTEST_4cm,smooth_OccuTEST_4cm,TotalOccu_4cm] = OccupancyMapSpeed1cms_trainingSessions(Borders,smoothX,smoothY,SpeedOver1cm)
%Calculates occupancy map for X,Y coordinates
%   This funcion receives as inputs the X,Y coordinates extracted from
%   behavioural video, timestamps of each coordinate,borders of maze,
%   pix2cm ratio, binning size(in cm). It spits out smoothed cm
%   coordinates, matrix of occupancy map in seconds

%% Calculatin 4cm bins similar to events 
Borders_4CM=Borders/40;
OccuTEST_4cm=zeros(26,32); %creates a matrix of zeros for the event map in bins of 1cm
NaNcounter=0;
for i = 1:length(smoothX)
    if  ~isnan(smoothX(i)) &  ~isnan(smoothY(i)) & SpeedOver1cm(i)==1  %for all the X and Y positions that are not NaNs, and that speed is over 1cm/s, add one sample frequency (0.05s) to the pixel occupancy map
        indexCOL= round(smoothX(i)/40); %truncate smooth X and Y to turn into pixel index again
        indexROW= round(smoothY(i)/40);
        if ~isnan(OccuTEST_4cm(indexROW,indexCOL)) %if there is already an occurrance at that bin, +0.050 because I am using only Syn Out frames
             OccuTEST_4cm(indexROW,indexCOL)=OccuTEST_4cm(indexROW,indexCOL)+0.050;
        elseif isnan(OccuTEST_4cm(indexROW,indexCOL)) %if that's the first occurance, it receives 0.050 because I am using only Syn Out frames
             OccuTEST_4cm(indexROW,indexCOL)=0.050;
        end
    elseif isnan(smoothX(i)) ||  isnan(smoothY(i))
        NaNcounter=NaNcounter+1;
    end
   
end
TotalOccu_4cm=sum((OccuTEST_4cm),'all','omitnan');
%% Smooth occupancy
smooth_OccuTEST_4cm=smoothdata2(OccuTEST_4cm,'gaussian',5,'omitnan');

%% And re-insert NaNs
[NaNrow, NaNcol] = find(OccuTEST_4cm==0);
for i=1:length(NaNcol)
    smooth_OccuTEST_4cm(NaNrow(i),NaNcol(i))=NaN;
end
 %%

%  [NaNrow, NaNcol] = find(isnan(OccuTEST_4cm));
% for i=1:length(NaNcol)
%     smooth_Event_cells_4cm(NaNrow(i),NaNcol(i))=NaN;
% end

end