function [PVxcorr_map,PVxcorr_pvals] =corrPV(animal_folder,type_of_session,corresp_table_CSV_file,PC_dot_mat_filename)
%UNTITLED10 Summary of this function goes here
%   Detailed explanation goes here
%% First get rate maps from activeBothSessions_list function
[cells_in_both_sessions_list,PCs_in_both_sessions_list,PC_only_first_list,PC_only_second_list] = activeBothSessions_list(corresp_table_CSV_file,animal_folder,type_of_session,PC_dot_mat_filename);

%% Now calculate PV between 2 sessions. 1st step: get value of rate map for all bins visited in boths sessions
%in a cell x bin matrix


%first make 3D array with stacked rate maps from PCs
n_cells=height(PCs_in_both_sessions_list);
Ms1=zeros(26,32,n_cells);
Ms2=zeros(26,32,n_cells);
for i=1:n_cells
    Ms1(:,:,i)=PCs_in_both_sessions_list{i,2};
    Ms2(:,:,i)=PCs_in_both_sessions_list{i,4};

end

%% give error if not 3D array
if numel(size(Ms1)) ~= 3
   error('FRmapPvecXcorr: Ms1 must be a 3D array');
end

if numel(size(Ms2)) ~= 3
   error('FRmapPvecXcorr: Ms2 must be a 3D array');
end

if size(Ms1,1) ~= size(Ms2,1) || size(Ms1,2) ~= size(Ms2,2) || size(Ms1,3) ~= size(Ms2,3)
   error('FRmapPvecXcorr: Ms1 and Ms2 must have the same shape');
end
%%

% replace NaNs by zeros in both input 3D arrays
Ms1(isnan(Ms1)) = 0;
Ms2(isnan(Ms2)) = 0;

% prepare storage for output
PVxcorr_map = nan(size(Ms1,1), size(Ms1,2));
PVxcorr_pvals = ones(size(Ms1,1), size(Ms1,2));

% need vectorization, but ... 
for row = 1:size(PVxcorr_map,1)
   for col = 1:size(PVxcorr_map,2)
      PV1 = squeeze(Ms1(row,col,:));
      PV2 = squeeze(Ms2(row,col,:));
      if isempty(find(or(isnan(PV1), isnan(PV2)) == 1, 1))
         % skip pixel if one of PVs contain all zeros.
         if isempty(find(PV1 ~= 0, 1)), continue; end;
         if isempty(find(PV2 ~= 0, 1)), continue; end;
         [PVxcorr_map(row,col), PVxcorr_pvals(row,col)] = corr(PV1,PV2, 'type', 'Pearson');
      end
   end
end
PVxcorr_pvals(PVxcorr_pvals==1)=NaN;

end