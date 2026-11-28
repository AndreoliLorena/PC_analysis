function [CSV_Events_File, GPIO_CSV_File,Traces_CSV_File,props_Traces_CSV_File] = find_csv_files
%FIND_CSV_FILS Summary of this function goes here
%   Detailed explanation goes here
%get name of all csv files in the folder
CSV_Events_temp=dir('*events.csv*');
CSV_Events_File=CSV_Events_temp(end).name; 
GPIO_CSV_temp=dir('*GPIO.csv*');
GPIO_CSV_File=GPIO_CSV_temp(end).name;
Traces_CSV_temp=dir('*traces.csv*');
Traces_CSV_File=Traces_CSV_temp(end).name;
props_Traces_CSV_temp=dir('*traces-props.csv*');
props_Traces_CSV_File=props_Traces_CSV_temp(end).name;
end

