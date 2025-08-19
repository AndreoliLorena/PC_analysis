function [shuffled_SI] = traces_shuffleSI_newShuffle3(number_of_shuffles,smoothX,smoothY,SpeedOver1cm,indexes,deltaFoverF_valid,n_accepted_neurons,smooth_OccuTEST_4cm)
%
%%
%first remove xy coordinates when animal was below 1cm/s
smoothX_speedOver1cm=smoothX.*SpeedOver1cm;
smoothY_speedOver1cm=smoothY.*SpeedOver1cm;
%transform 0s to NaNs for making my life easier in the future
smoothX_speedOver1cm(smoothX_speedOver1cm == 0) = NaN;
smoothY_speedOver1cm(smoothY_speedOver1cm == 0) = NaN;


%% First make transients shuffleable

transients_when_maze=deltaFoverF_valid(indexes,:) .* (SpeedOver1cm > 0); %to exclude moments where speed is less than 1cm/s

temp=transients_when_maze>0;
temp=cat(1,zeros(1,n_accepted_neurons),temp);

[row,col]=find(diff(temp,1,1)>0); %REMEMBER: add +1 to all row indexes. Column indexes are ok! 
%row=row+1; %add 1 because when using diff, you find the value right before the non zero
[neurons_transients_when_maze,ia,~]=unique(col); %will use ia to get the number of transients

new_neuron=[1;diff(col)]; %vector where non zero means it's a new neuron
[a,b] = histc(col,unique(col)); %to get number of transient per neuron
temp_number_of_transient = a(b);
number_of_transients=zeros(1,n_accepted_neurons);
number_of_transients(neurons_transients_when_maze)=temp_number_of_transient(ia);

max_transient=number_of_transients(mode(col));
row_col_size_transients_when_maze=cell(max_transient,n_accepted_neurons);  


for transient=1:length(row) 
   
    if new_neuron(transient)>0
       size_of_transient=1;
       transient_counter=1;
       while_counter=1;
       while temp(row(transient)+while_counter,col(transient))==1
           size_of_transient=size_of_transient+1;
           while_counter=while_counter+1;
           if row(transient)+while_counter > length(temp) 
               break
           end
       end
       row_col_size_transients_when_maze{1,col(transient)}=[row(transient),col(transient),size_of_transient];
   
    elseif new_neuron(transient)==0
       size_of_transient=1;
       transient_counter=transient_counter+1;
       while_counter=1;
       
       if row(transient)+while_counter <= length(temp)
       while temp(row(transient)+while_counter,col(transient))==1
           size_of_transient=size_of_transient+1;
           while_counter=while_counter+1;
           if row(transient)+while_counter > length(temp)
               break
           end
       end
       row_col_size_transients_when_maze{transient_counter,col(transient)}=[row(transient),col(transient),size_of_transient];
       elseif row(transient) == length(temp)
           row_col_size_transients_when_maze{transient_counter,col(transient)}=[row(transient),col(transient),size_of_transient];

       end
   
    end

end

%% Now make 1000 suffles

shuffled_SI=NaN(number_of_shuffles,n_accepted_neurons); %makes temporary matrix of 1000rows and number_of_neurons columns
for k = 1:number_of_shuffles
    disp(k)
    shuffled_activity_bin_4cm=cell(n_accepted_neurons,1);
    shuffled_transients_when_maze=zeros(size(transients_when_maze));
    for neuron=1:n_accepted_neurons
    
        if ~isempty(row_col_size_transients_when_maze{1,neuron})
            
            %total_transient_frames=0;
            temp_transients=cell(1,number_of_transients(neuron));
            %possible_randoms=1:height(shuffled_transients_when_maze);
            
            for transient=1:number_of_transients(neuron)    
                r_start=row_col_size_transients_when_maze{transient,neuron}(1);
                size_of_transient=row_col_size_transients_when_maze{transient,neuron}(3);
                
                imax=height(shuffled_transients_when_maze)-size_of_transient;
                rand_position=randi(imax);
                temp_transients{transient}= transients_when_maze(r_start:r_start+(size_of_transient-1),neuron);
                
                times_reRandomising=0;
                while ~ all(shuffled_transients_when_maze(rand_position:rand_position+(size_of_transient-1),neuron)==0)
                    %imax=height(shuffled_transients_when_maze)-size_of_transient;
                    rand_position=randi(imax);
                    times_reRandomising=times_reRandomising+1;
                    if times_reRandomising > 1000
                        break %don't know how to make a better mechanism in case can't find a place to put transient. Not ideal cause a few might be overwritten
                    end
                   
                end
                shuffled_transients_when_maze(rand_position:rand_position+(size_of_transient-1),neuron)=temp_transients{transient};

            end
            
            
            
            
            % for transient=1:number_of_transients(neuron)
            %     total_transient_frames=total_transient_frames+row_col_size_transients_when_maze{transient,neuron}(1);  
            % 
            %     %get all transients as well! 
            %     r_start=row_col_size_transients_when_maze{transient,neuron}(1);
            %     size_of_transient=row_col_size_transients_when_maze{transient,neuron}(3);
            %     temp_transients{transient}= transients_when_maze(r_start:r_start+(size_of_transient-1),neuron);
            % 
            %     temp_shuffle=shuffled_transients_when_maze(:,neuron);
            %     random_position=possible_randoms(randi(length(possible_randoms)));
            % 
            %     shuffled_transients_when_maze(random_position:random_position+(size_of_transient-1),neuron)=temp_transients{transient};
            %     if height(shuffled_transients_when_maze)>height(transients_when_maze)
            %         shuffled_transients_when_maze(height(transients_when_maze)+1:end,:)=[];
            %     end
            %     %remove the positions from possible_randoms
            %     posi_to_remove=random_position:random_position+(size_of_transient-1);
            %     %find indexes of those values in possible_randoms
            %     [~,posi_indexes] = intersect(possible_randoms,posi_to_remove,'stable');
            %     possible_randoms(posi_indexes)=[];
            % 
            %     %have to fix this later, but for now I remove by hand,
            %     %whatever exceeds the original size of the matrix
            % 
            % 
            % end
        
        end

        shuffled_activity_bin_4cm{neuron}=zeros(26,32);

        X_when_transient=smoothX_speedOver1cm .* (shuffled_transients_when_maze(:,neuron) > 0);
        cols=round(X_when_transient/40);
        cols(cols==0)=NaN;
        
        Y_when_transient=smoothY_speedOver1cm .* (shuffled_transients_when_maze(:,neuron) > 0);
        rows=round(Y_when_transient/40);
        rows(rows==0)=NaN;
    
        for transient = 1:length(X_when_transient)
            if ~isnan(cols(transient))
                shuffled_activity_bin_4cm{neuron}(rows(transient),cols(transient))= ...
                    shuffled_activity_bin_4cm{neuron}(rows(transient),cols(transient))+shuffled_transients_when_maze(transient,neuron);
            end
        end

    end

    [tempSpatialInfo] = traces_SpatialInfo(shuffled_activity_bin_4cm,smooth_OccuTEST_4cm,n_accepted_neurons);
    shuffled_SI(k,:)=tempSpatialInfo;
    
    
end

    
    %calculate spatial information and store in shuffled_SI(

end
%%
