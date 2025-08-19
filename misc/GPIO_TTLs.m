function [ins_start_TTLs,ins_choice_TTLs,ins_end_TTLs] = GPIO_TTLs(GPIO_CSV_File)
%UNTITLED Gets initial, final and sensor TTLs from inscopix aka GPIO 2,4,3
%   Detailed explanation goes here
Table_GPIO = readtable(GPIO_CSV_File);
%%
ins_SyncOut_rows = (Table_GPIO.Value == 1 & (matches(Table_GPIO.ChannelName,"BNC Sync Output"))); %makes boolean vector on which indexes of table T there is a sync output with value 1
ins_SyncON = find(ins_SyncOut_rows==1); %gets index of sync out on TTLs
ins_SynOutTTLs=table2array(Table_GPIO(ins_SyncON,1)); %gets timestamps of all TTLs on
ins_SynOutTTLs_sec= ins_SynOutTTLs-ins_SynOutTTLs(1);

%% Gets TTLs from GPIO-2 which is the starting ttls sent from arduino
ins_rows_start = matches(Table_GPIO.ChannelName,"GPIO-2"); %finds index of GPIO-2 rows

ins_start_VoltageON=table2array(Table_GPIO(ins_rows_start,3)); %gets values of TTL ON
ins_start_VoltageONTimestamps=table2array(Table_GPIO(ins_rows_start,1)); %gets timestamps of same TTL on
ins_start_ONindex_higher=(find(ins_start_VoltageON>40000)); %there's something wrong with GPIO-2 so have to find the values that are higher than 4V or 40000
ins_start_Voltage_ON_Timestamps_4V=ins_start_VoltageONTimestamps(ins_start_ONindex_higher);
%ins_start_Voltage_ON_Timestamps_4V_sec=ins_start_Voltage_ON_Timestamps_4V-ins_SynOutTTLs(1); %run this if you need to check the times in seconds with IDPS

ins_start_VoltageONTimestamps_diff_4V=diff(ins_start_Voltage_ON_Timestamps_4V); %subtracts all timestamps by the last
ins_start_ONindex_4V=(find(ins_start_VoltageONTimestamps_diff_4V>0.01))+1; %finds timestamps of first TTL ON sample (value 0.01 was chosen by the voices of my head)
ins_start_TTLs=[ins_start_Voltage_ON_Timestamps_4V(1);ins_start_Voltage_ON_Timestamps_4V(ins_start_ONindex_4V)]; %timestamp of TTLs manually add the first TTL because the way I'm selecting them, it misses the first one
%ins_start_TTLs_4V_sec=ins_start_TTLs_4V-ins_SynOutTTLs(1); %run this if you need to check the times in seconds with IDPS

%% Gets TTLs from GPIO-3 which is the choice TTL when animal enters an arm and sensor is activates
ins_rows_choice = matches(Table_GPIO.ChannelName,"GPIO-3"); %finds index of GPIO-3 rows

ins_choice_VoltageON=table2array(Table_GPIO(ins_rows_choice,3)); %gets values of TTL ON
ins_choice_VoltageONTimestamps=table2array(Table_GPIO(ins_rows_choice,1)); %gets timestamps of same TTL on
ins_choice_ONindex_higher=(find(ins_choice_VoltageON>40000)); %there's something wrong with GPIO-3 so have to find the values that are higher than 4V or 40000
ins_choice_Voltage_ON_Timestamps_4V=ins_choice_VoltageONTimestamps(ins_choice_ONindex_higher);
%ins_choice_Voltage_ON_Timestamps_4V_sec=ins_choice_Voltage_ON_Timestamps_4V-ins_SynOutTTLs(1); %run this if you need to check the times in seconds with IDPS

ins_choice_VoltageONTimestamps_diff_4V=diff(ins_choice_Voltage_ON_Timestamps_4V); %subtracts all timestamps by the last
ins_choice_ONindex_4V=(find(ins_choice_VoltageONTimestamps_diff_4V>1))+1; %finds timestamps of first TTL ON sample (value 1 was chosen by checking a few of the TTLs hehe
ins_choice_TTLs=[ins_choice_Voltage_ON_Timestamps_4V(1);ins_choice_Voltage_ON_Timestamps_4V(ins_choice_ONindex_4V)]; %timestamp of TTLs manually add the first TTL because the way I'm selecting them, it misses the first one
%ins_choice_TTLs_4V_sec=ins_choice_TTLs_4V-ins_SynOutTTLs(1); %run this if you need to check the times in seconds with IDPS

%% Gets TTLs from GPIO-4 which is the ending ttls sent from arduino
ins_rows_end = matches(Table_GPIO.ChannelName,"GPIO-4"); %finds index of GPIO-4 rows

ins_end_VoltageON=table2array(Table_GPIO(ins_rows_end,3)); %gets values of TTL ON
ins_end_VoltageONTimestamps=table2array(Table_GPIO(ins_rows_end,1)); %gets timestamps of same TTL on
ins_end_ONindex_higher=(find(ins_end_VoltageON>40000)); %there's something wrong with GPIO-4 so have to find the values that are higher than 4V or 40000
ins_end_Voltage_ON_Timestamps_4V=ins_end_VoltageONTimestamps(ins_end_ONindex_higher);
%ins_end_Voltage_ON_Timestamps_4V_sec=ins_end_Voltage_ON_Timestamps_4V-ins_SynOutTTLs(1); %run this if you need to check the times in seconds with IDPS

ins_end_VoltageONTimestamps_diff_4V=diff(ins_end_Voltage_ON_Timestamps_4V); %subtracts all timestamps by the last
ins_end_ONindex_4V=(find(ins_end_VoltageONTimestamps_diff_4V>0.01))+1; %finds timestamps of first TTL ON sample (value 0.01 was chosen by the voices of my head)
ins_end_TTLs=[ins_end_Voltage_ON_Timestamps_4V(1);ins_end_Voltage_ON_Timestamps_4V(ins_end_ONindex_4V)]; %timestamp of TTLs manually add the first TTL because the way I'm selecting them, it misses the first one
%ins_end_TTLs_4V_sec=ins_end_TTLs_4V-ins_SynOutTTLs(1); %run this if you need to check the times in seconds with IDPS

end

