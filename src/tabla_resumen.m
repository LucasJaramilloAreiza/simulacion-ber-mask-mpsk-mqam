function T = tabla_resumen(resultados, archivo_csv, Rb, ber_obj)

    if nargin < 2, archivo_csv = ''; end
    if nargin < 3 || isempty(Rb), Rb = 1e3; end
    if nargin < 4 || isempty(ber_obj), ber_obj = 1e-4; end

    n = numel(resultados);
    [Esquema, M, k, Rs, BW, eta, eta_nyq, dmin, teo, sim, dif] = deal(cell(n, 1));
    for i = 1:n
        r = resultados(i);
        S = constelacion(r.esquema, r.M);
        D = abs(S - S.');
        D(logical(eye(r.M))) = Inf;
        Esquema{i} = sprintf('%d-%s', r.M, upper(r.esquema));
        M{i}    = r.M;
        k{i}    = r.k;
        Rs{i}   = Rb / r.k;
        BW{i}   = 2 * Rb / r.k;
        eta{i}  = Rb / BW{i};
        eta_nyq{i} = r.k;
        dmin{i} = min(D(:));
        teo{i}  = ebn0_requerido(@(x) teoria_pb(r.esquema, r.M, x), ber_obj);
        sim{i}  = ebn0_requerido(r.ber, ber_obj, r.EbN0_dB);
        dif{i}  = sim{i} - teo{i};
    end
    T = table(Esquema, cell2mat(M), cell2mat(k), cell2mat(Rs), cell2mat(BW), ...
              cell2mat(eta), cell2mat(eta_nyq), round(cell2mat(dmin), 4), ...
              round(cell2mat(teo), 3), round(cell2mat(sim), 3), round(cell2mat(dif), 3), ...
              'VariableNames', {'Esquema', 'M', 'k', 'Rs_baud', 'BW_Hz', 'eta_lobulo', ...
                                'eta_Nyquist', 'dmin_norm', 'EbN0_teo_dB', 'EbN0_sim_dB', 'Dif_dB'});
    if ~isempty(archivo_csv)
        writetable(T, archivo_csv);
    end
end
