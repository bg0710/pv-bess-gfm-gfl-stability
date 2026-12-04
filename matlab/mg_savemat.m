function mg_savemat(name, S)
%MG_SAVEMAT  Save the fields of struct S to results/<name>.mat in the current
%   folder; if that folder cannot be written (protected or cloud-synced
%   folder), save to MATLAB's temp folder instead and say where.
d = fullfile(pwd, 'results');
try
    if exist(d, 'dir') ~= 7, mkdir(d); end
    f = fullfile(d, [name '.mat']);
    save(f, '-struct', 'S');
catch
    f = fullfile(tempdir, [name '.mat']);
    save(f, '-struct', 'S');
end
fprintf('Results saved to %s\n', f);
end
