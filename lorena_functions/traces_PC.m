function [outputArg1,outputArg2] = traces_PC(inputArg1,inputArg2)
%TRACES_PC Summary of this function goes here
%   Detailed explanation goes here
outputArg1 = inputArg1;
outputArg2 = inputArg2;

%% load traces

%% smooth traces
%damien smoothing smoothed_calcium   = smoothdata(calcium_traces, 2, 'gaussian', 20);


%% --- ii) Define Valid Calcium events
% -------------------------------------------------------------------------
% - Valid Calcium Transient (Schnitzer lab requirements)
%   i) significant above 2 sigma for at least 10 frames ~ 500ms
%  ii) events separation > 6 frames 300ms
% -------------------------------------------------------------------------
deltaFoverF = smoothed_calcium;
deltaFoverF_valid = zeros(size(deltaFoverF));
for ii=1:num_cells
    % Schnitzer lab criteria
    % Keep only significant signals
    limit = mean(deltaFoverF(ii,:)) + 2*std(deltaFoverF(ii,:));
    deltaFoverF_valid(ii,:) = ...
        deltaFoverF(ii,:) .* (deltaFoverF(ii,:) > limit);
    % Remove evts too short to be calcium transients
    deltaFoverF_valid(ii,:) = ...
        zero_out_seq_shorterthan(deltaFoverF_valid(ii,:),10);
    % Merge consecutive events closer than
    deltaFoverF_valid(ii,:) = ...
        merge_seq_shorterthan(deltaFoverF_valid(ii,:),6);
end

%% --- Visualize a sample of calcium traces
if (visu_flag)
    figure;
    t = tiledlayout( 4, 4, 'TileSpacing','compact','Padding','tight');
    cellidx = randperm(num_cells,16);
    for ii = 1 : 16
        nexttile
        plot(time/samplerate,deltaFoverF(cellidx(ii),:));
        hold on;
        plot(time/samplerate,deltaFoverF_valid(cellidx(ii),:));
        plot(time/samplerate,deltaFoverF_valid(cellidx(ii),:).*Sel_moving);
        xlabel('time in seconds')
        ylabel('DFoF ')
    end
    legend({'all','valid','valid & Speed'});
    title(t,'detlaF over F - Valid transients')
    clear t;
end
clear cellidx limit;
end

