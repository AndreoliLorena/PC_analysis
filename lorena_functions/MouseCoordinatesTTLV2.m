
function [Coordinates, Borders, video_frames,SynOutTSNeura] = MouseCoordinatesTTLV2(videofile,TTL_insco2neuraUnix,NeuralynxStart,bordersPIX,central_mask)
%This function goes through a video file, extracting the coordinates of
%mouse in each frame that was closest in time with frames of calcium
%imaging. 
%   This function receives as inputs the name of the video file, the TTLs
%   of Syn Out and start time recorded by neuralynx (python code), and the
%   borders of the maze

%% Step 1 open video and extract video information
tic
Vid = VideoReader(videofile);
%Vid = VideoReader('VT1.mp4');
video_frames = Vid.NumFrames;
fs=40;%for now leave fs as 40Hz, but if other people want to use this code, probably include this value as an input
ts=1/fs;


%% Step 2 select frames that are closer to when calcium img was acquired through syn out TTLs
%Get behav video frames closer to when calcium was acquired
vid_TimeStamps=linspace(NeuralynxStart,NeuralynxStart+(video_frames*ts),video_frames);%creates timestamp for each behaviour using unix time based on start time recording extracted from python code (Events.nev)
CalcicumBehavSynTS=zeros(1,length(TTL_insco2neuraUnix));
vid_TimeStampsCalciumIndex=zeros(1,length(TTL_insco2neuraUnix));
for i = 1:length(TTL_insco2neuraUnix)
    [~,j] = min(abs(vid_TimeStamps-TTL_insco2neuraUnix(i))); %find index of closest value of TTL_insco2neuraUnix(i) in vid_TimeStams
    CalcicumBehavSynTS(i)=vid_TimeStamps(j);
    vid_TimeStampsCalciumIndex(i)=j;
end

SynOutTSNeura=CalcicumBehavSynTS;%timestamp of behaviour frames closest to syn out ts

Coordinates = NaN(length(vid_TimeStampsCalciumIndex),2);%I recently changed this, check with next video if number of coordinates is correct
%double check if the timestamps are correct by plotting them
%%
%Maybe add parameters here (like size of the the blob etc)
%parameters

% Display random frame
%frame_i    = randi(video_frames);
%init_frame = read(Vid,frame_i);

%Display initial frame
%frame_i    = randi(video_frames);
init_frame = read(Vid,1);


%% Step 3 get ROI and background of maze - Interactive version
% disp('*** Select ROI for mouse tracking');
% h1 = figure;
% is_ok = false;
% imshow(init_frame);
% Borders = bordersPIX;
% hold on
% plot([Borders(:,1);Borders(1,1)] , [Borders(:,2);Borders(1,2)], ...
%     'LineWidth',2,'Color','r')


% Confirm if you want to use pre-selected maze ROI designed exclusively by past you
% answer = input('Would you like to use this ROI? If yes, enter Y. If not, enter No \n', 's');
% 
%     if (strcmpi(answer,'y'))
%         is_ok = true;
%     elseif (strcmpi(answer,'n'))
%         is_ok = false;
% 
%     end
% 
% 
% while is_ok == false
%     extremities_ROI = input('How many extremities does your maze have? (i.e, open field = 4, lorena maze = 16) \n');
%     % Get borders from click
%     textvalue = ['Please select the ' num2str(extremities_ROI) ' extremities of maze of the maze'];
%     RGB = insertText(init_frame,[10 10],textvalue,'AnchorPoint','LeftTop','FontSize',25);
%     imshow(RGB);
%     Borders = ginput(extremities_ROI);
%     hold on
%     plot([Borders(:,1);Borders(1,1)] , [Borders(:,2);Borders(1,2)], ...
%         'LineWidth',2,'Color','r')
% 
%     % Confirm or try again
%     answer = input('Are the borders ok? If yes, enter Y. If not, enter No \n', 's');
% 
%     if (strcmpi(answer,'y'))
%         is_ok = true;
%         bordersfile = strrep(videofile,'.mp4','_borders.mat'); %saves border under the name of your video file
%         save(bordersfile,'Borders');
%     end
% end
% 
% % Confirm if the first frame can be used as backgroun
% answer = input('Would you like to use this frame as a background reference? If yes, enter Y. If not, enter No \n', 's');
% 
%     if (strcmpi(answer,'y'))
%         backgroundImg = init_frame; %get background image from initial frame
% 
%     end
% 
% close(h1);
% %clear('frame_i');
%% Step 3 get ROI and background of maze - Non-Interactive version
Borders = bordersPIX;
backgroundImg = init_frame;

%% Mask regions outside of ROI  
maskedBackground = MaskImage(backgroundImg, Borders);
%figure;imshow(maskedBackground,[]);
%add save masked background so you can use across animals?
h1=figure;

video_frames = Vid.NumFrames;
counter=0;
for i = 1:length(vid_TimeStampsCalciumIndex)
   counter=counter+1;
   video_index=vid_TimeStampsCalciumIndex(i);
   maskedFrame = MaskImage(read(Vid,video_index), Borders);         
   subtracted = SubtractBackground(maskedFrame,maskedBackground,central_mask);
   [Coordinates(i,1), Coordinates(i,2)] = GetMouse(subtracted);
   figure(h1);
   subplot(2,1,1);
   imshow(maskedFrame,[]);
   hold on;
   plot(Coordinates(i,1), Coordinates(i,2), 'r+', 'LineWidth', 2, 'MarkerSize', 10)
   hold off
   title(counter)
   subplot(2,1,2);
   imshow(subtracted,[]);
   hold on;
   plot(Coordinates(i,1), Coordinates(i,2), 'r+', 'LineWidth', 2, 'MarkerSize', 10)
   hold off
   title(counter)
   drawnow;
   if (mod(i,1000)==0)
       fprintf('%i frames processed \n',i);
   end
end

toc
fprintf('The elapsed time is %i  \n',toc);
end






