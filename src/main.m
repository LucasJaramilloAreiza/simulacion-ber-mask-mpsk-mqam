forzar = false;

raiz = fileparts(fileparts(mfilename('fullpath')));
addpath(fullfile(raiz, 'src'));
dir_res = fullfile(raiz, 'results');
if ~isfolder(dir_res), mkdir(dir_res); end
archivo = fullfile(dir_res, 'ber_results.mat');

casos = {'ask', 4; 'ask', 8; 'ask', 16; ...
         'psk', 4; 'psk', 8; 'psk', 16; ...
         'qam', 4; 'qam', 8; 'qam', 16};
EbN0_dB = 0:0.5:24;

for i = 1:size(casos, 1)
    constelacion(casos{i, 1}, casos{i, 2}, true);
end

if isfile(archivo) && ~forzar
    fprintf('\nUsando resultados guardados: %s (forzar = false)\n', archivo);
    load(archivo, 'resultados', 'info');
else
    rng(2026);
    opciones = struct('simbolos_bloque', 1e5, 'min_errores', 200, ...
                      'max_bits', 1e7, 'ber_minima', 1e-6, 'verboso', true);
    t0 = tic;
    for i = 1:size(casos, 1)
        fprintf('\n== %d-%s ==\n', casos{i, 2}, upper(casos{i, 1}));
        resultados(i) = montecarlo_ber(casos{i, 1}, casos{i, 2}, EbN0_dB, opciones);
    end
    info = struct('fecha', char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm')), ...
                  'version_matlab', version, 'semilla', 2026, 'opciones', opciones, ...
                  'duracion_s', toc(t0));
    save(archivo, 'resultados', 'info', 'casos', 'EbN0_dB');
    fprintf('\nGuardado %s (%.0f s)\n', archivo, info.duracion_s);
end

T = tabla_resumen(resultados, fullfile(dir_res, 'tabla_resumen.csv'));
disp(T);

if ~isfile(fullfile(dir_res, 'tabla_simulink.csv')) || forzar
    if license('test', 'Simulink') && ~isempty(ver('simulink'))
        crear_modelo_simulink(true);
    else
        warning('main:simulink', 'Simulink no esta instalado: se omite la validacion en Simulink.');
    end
else
    fprintf('Usando results/tabla_simulink.csv (forzar = false)\n');
end
