function [ins_SynOutTTLs,ins_DoricONINITTL,diff_ts_synOut] = get_GPIO(GPIO_CSV_File,Traces_CSV_File)
%UNTITLED Summary of this function goes here
%   Detailed explanation goes here
%CSV_File = 'BL263_GPIO_hab1.csv'; %name of the csv file exported by IDPS 
Table_GPIO = readtable(GPIO_CSV_File);
Table_Traces = readtable(Traces_CSV_File);%so I can get the timestamp zero and compare to syn out

%%
ins_SyncOut_rows = (Table_GPIO.Value == 1 & (matches(Table_GPIO.ChannelName,"BNC Sync Output"))); %makes boolean vector on which indexes of table T there is a sync output with value 1
ins_SyncON = find(ins_SyncOut_rows==1); %gets index of sync out on TTLs
ins_SynOutTTLs=table2array(Table_GPIO(ins_SyncON,1)); %gets timestamps of all TTLs on
%%
ins_rowsDoric = matches(Table_GPIO.ChannelName,"GPIO-1"); %finds index of GPIO-1 rows
ins_DoricVoltageON=Table_GPIO(ins_rowsDoric,3); %gets values of TTL on 
ins_DoricVoltageONTimestamps=Table_GPIO(ins_rowsDoric,1); %gets timestamps of same TTL on
ins_DoricVoltageON=table2array(ins_DoricVoltageON); %transforms to array
ins_DoricVoltageONTimestamps=table2array(ins_DoricVoltageONTimestamps);%transforms to array
ins_DoricVoltageON_diff=diff(ins_DoricVoltageON); %don't remeber why I put this I don't think I'm using it
ins_DoricVoltageONTimestamps_diff=diff(ins_DoricVoltageONTimestamps); %subtracts all timestamps by the last 
ins_DoricONindex=(find(ins_DoricVoltageONTimestamps_diff>0.01))+1; %finds timestamps of first TTL ON sample (value 0.01 was chosen by the voices of my head)
ins_DoricONINITTL=ins_DoricVoltageONTimestamps(ins_DoricONindex); %timestamp of TTLs
%ins_DoricONINITTLsec=ins_DoricONINITTL-ins_DoricONINITTL(1); %THIS ISWRONG

%%
first_timestamp_traces = table2array(Table_Traces(1,1));
first_timestamp_synOut = ins_SynOutTTLs(1);
diff_ts_synOut= first_timestamp_traces - first_timestamp_synOut;
end

