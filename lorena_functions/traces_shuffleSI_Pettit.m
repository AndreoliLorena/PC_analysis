function [shuffled_SI] = traces_shuffleSI_Pettit(number_of_shuffles,smoothX,smoothY,indexes,deltaFoverF_valid,n_accepted_neurons,smooth_OccuTEST_4cm)
%% calculate spatial information from shuffled data
%get 1000 spatial informations
%calculate mean and std
%do mean + std, if SI > (mean+std) then PLACE CELL
%number_of_shuffles = 1000;
%number_of_neurons=length(neuron_ts);
shuffled_SI=NaN(number_of_shuffles,n_accepted_neurons); %makes temporary matrix of 1000rows and number_of_neurons columns
%shuffled_pos_at_spikes=cell(number_of_neurons,1);%this will become a cell with cells of positions X Y in pixels of where mouse was when transient occured
    
for k = 1:number_of_shuffles
    disp(k)
    %tempPF_4cm_lines=[];
    %tempSpatialInfo=[];
    
    number_of_timesteps = 1:length(smoothX);
    % t_shuffle = randperm(number_of_timesteps);
    rand_lag=randi(length(smoothX));
    t_shuffle=circshift(number_of_timesteps,rand_lag);
    lag_X = smoothX(t_shuffle);
    lag_Y = smoothY(t_shuffle);

   
    division=fix(length(lag_X)/6);
    perm_options = randperm(6);
    temp_cell=cell(2,6);
    for block=1:6
        if block ~= 6
            start1=((block-1)*(division))+1;
            finale=start1+(division-1);
            temp_cell{1,perm_options(block)}=lag_X(start1:finale);
            temp_cell{2,perm_options(block)}=lag_Y(start1:finale);
    
        elseif block == 6
            start1=((block-1)*(division))+1;
            temp_cell{1,perm_options(block)}=lag_X(start1:end);
            temp_cell{2,perm_options(block)}=lag_Y(start1:end);
        end
    
    end
    shuffled_X = reshape(vertcat(temp_cell{1,:}).',1,[]);
    shuffled_Y = reshape(vertcat(temp_cell{2,:}).',1,[]);

    
    
    Activity_bin_4cm=cell(n_accepted_neurons,1);
    for i = 1:n_accepted_neurons
        Activity_bin_4cm{i}=zeros(26,32);
    
        X_when_transient=shuffled_X .* (deltaFoverF_valid(indexes,i) > 0);
        cols=round(X_when_transient/40);
        cols(cols==0)=NaN;
        
        Y_when_transient=shuffled_Y .* (deltaFoverF_valid(indexes,i) > 0);
        rows=round(Y_when_transient/40);
        rows(rows==0)=NaN;
    
        for j = 1:length(X_when_transient)
            if ~isnan(cols(j))
                Activity_bin_4cm{i}(rows(j),cols(j))= ...
                    Activity_bin_4cm{i}(rows(j),cols(j))+deltaFoverF_valid(j,i);
            end
        end
    
    end

    [tempSpatialInfo] = traces_SpatialInfo(Activity_bin_4cm,smooth_OccuTEST_4cm,n_accepted_neurons);
    shuffled_SI(k,:)=tempSpatialInfo;
    %calculate spatial information and store in shuffled_SI(
end

end
%%
