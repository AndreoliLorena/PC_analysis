function [shuffled_SI] = traces_shuffleSI_newShuffle(number_of_shuffles,smoothX,smoothY,SpeedOver1cm,indexes,deltaFoverF_valid,n_accepted_neurons,smooth_OccuTEST_4cm)
%
%%
%first remove xy coordinates when animal was below 1cm/s
smoothX_speedOver1cm=smoothX.*SpeedOver1cm;
smoothY_speedOver1cm=smoothY.*SpeedOver1cm;
%transform 0s to NaNs for making my life easier in the future
smoothX_speedOver1cm(smoothX_speedOver1cm == 0) = NaN;
smoothY_speedOver1cm(smoothY_speedOver1cm == 0) = NaN;


%% First make transients shuffleable

shuffled_SI=NaN(number_of_shuffles,n_accepted_neurons); %makes temporary matrix of 1000rows and number_of_neurons columns
transients_when_maze=deltaFoverF_valid(indexes,:);
temp=transients_when_maze>0;

[row,col]=find(diff(temp,1,1)>0); %REMEMBER: add +1 to all row indexes. Column indexes are ok! 
row=row+1; %add 1 because when using diff, you find the value right before the non zero
[neurons_transients_when_maze,ia,~]=unique(col); %will use ia to get the number of transients

new_neuron=[1;diff(col)]; %vector where non zero means it's a new neuron
[a,b] = histc(col,unique(col)); %to get number of transient per neuron
temp_number_of_transient = a(b);
number_of_transients=zeros(1,n_accepted_neurons);
number_of_transients(neurons_transients_when_maze)=temp_number_of_transient(ia);

max_transient=number_of_transients(mode(col));
row_col_size_transients_when_maze=cell(max_transient,n_accepted_neurons);  


for j=1:length(row) 
   
    if new_neuron(j)>0
       size_of_transient=1;
       transient_counter=1;
       while_counter=1;
       while temp(row(j)+while_counter,col(j))==1
           size_of_transient=size_of_transient+1;
           while_counter=while_counter+1;
           if row(j)+while_counter > length(temp) 
               break
           end
       end
       row_col_size_transients_when_maze{1,col(j)}=[row(j),col(j),size_of_transient];
   
    elseif new_neuron(j)==0
       size_of_transient=1;
       transient_counter=transient_counter+1;
       while_counter=1;
       
       if row(j)+while_counter <= length(temp)
       while temp(row(j)+while_counter,col(j))==1
           size_of_transient=size_of_transient+1;
           while_counter=while_counter+1;
           if row(j)+while_counter > length(temp)
               break
           end
       end
       row_col_size_transients_when_maze{transient_counter,col(j)}=[row(j),col(j),size_of_transient];
       elseif row(j) == length(temp)
           row_col_size_transients_when_maze{transient_counter,col(j)}=[row(j),col(j),size_of_transient];

       end
   
    end

end

%% Now make 1000 suffles

shuffled_SI=NaN(number_of_shuffles,n_accepted_neurons); %makes temporary matrix of 1000rows and number_of_neurons columns
for k = 1:1000
    shuffled_activity_bin_4cm=cell(n_accepted_neurons,1);
    shuffled_transients_when_maze=zeros(size(transients_when_maze));
    for i=1:n_accepted_neurons
    
        if ~isempty(row_col_size_transients_when_maze{1,i})
            
            total_transient_frames=0;
            temp_transients=cell(1,number_of_transients(i));
            possible_randoms=1:height(shuffled_transients_when_maze);
            for j=1:number_of_transients(i)
                total_transient_frames=total_transient_frames+row_col_size_transients_when_maze{j,i}(1);  
            
                %get all transients as well! 
                r_start=row_col_size_transients_when_maze{j,i}(1);
                size_of_transient=row_col_size_transients_when_maze{j,i}(3);
                temp_transients{j}= transients_when_maze(r_start:r_start+(size_of_transient-1),i);
            
                temp_shuffle=shuffled_transients_when_maze(:,i);
                random_position=possible_randoms(randi(length(possible_randoms)));

                shuffled_transients_when_maze(random_position:random_position+(size_of_transient-1),i)=temp_transients{j};
                if height(shuffled_transients_when_maze)>height(transients_when_maze)
                    shuffled_transients_when_maze(height(transients_when_maze)+1:end,:)=[];
                end
                %remove the positions from possible_randoms
                posi_to_remove=random_position:random_position+(size_of_transient-1);
                %find indexes of those values in possible_randoms
                [~,posi_indexes] = intersect(possible_randoms,posi_to_remove,'stable');
                possible_randoms(posi_indexes)=[];
                
                %have to fix this later, but for now I remove by hand,
                %whatever exceeds the original size of the matrix


            end
        
        end

        shuffled_activity_bin_4cm{i}=zeros(26,32);

        X_when_transient=smoothX_speedOver1cm .* (shuffled_transients_when_maze(:,i) > 0);
        cols=round(X_when_transient/40);
        cols(cols==0)=NaN;
        
        Y_when_transient=smoothY_speedOver1cm .* (shuffled_transients_when_maze(:,i) > 0);
        rows=round(Y_when_transient/40);
        rows(rows==0)=NaN;
    
        for j = 1:length(X_when_transient)
            if ~isnan(cols(j))
                shuffled_activity_bin_4cm{i}(rows(j),cols(j))= ...
                    shuffled_activity_bin_4cm{i}(rows(j),cols(j))+shuffled_transients_when_maze(j,i);
            end
        end

    end

    [tempSpatialInfo] = traces_SpatialInfo(shuffled_activity_bin_4cm,smooth_OccuTEST_4cm,n_accepted_neurons);
    shuffled_SI(k,:)=tempSpatialInfo;
    
    
end


    
 
    %[tempSpatialInfo] = traces_SpatialInfo(shuffled_Activity_bin_4cm,smooth_OccuTEST_4cm,n_accepted_neurons);
    %shuffled_SI(k,:)=tempSpatialInfo;
    %calculate spatial information and store in shuffled_SI(

end
%%
