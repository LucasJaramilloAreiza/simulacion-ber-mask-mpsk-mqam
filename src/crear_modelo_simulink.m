function T = crear_modelo_simulink(ejecutar)

    if nargin < 1, ejecutar = true; end

    raiz = fileparts(fileparts(mfilename('fullpath')));
    addpath(fullfile(raiz, 'src'));
    mdl = 'modelo_tablero';
    archivo_mdl = fullfile(raiz, 'src', [mdl '.slx']);
    M = 16; k = log2(M);

    esquemas = {'ask', 'psk', 'qam'};
    puntos = struct('ask', [15 17 19 21], 'psk', [10 12 14 16], 'qam', [6 8 10 12]);

    bits_trama = k * 1e4;
    n_tramas = 100;

    if bdIsLoaded(mdl), close_system(mdl, 0); end
    if isfile(archivo_mdl), delete(archivo_mdl); end
    new_system(mdl);
    load_system({'commgenrandsrc3', 'commdigbbndam3', 'commdigbbndpm3', 'commchan3', 'commsink2', 'simulink'});
    lib = struct( ...
        'fuente', sprintf('commgenrandsrc3/Bernoulli Binary\nGenerator'), ...
        'awgn',   sprintf('commchan3/AWGN\nChannel'), ...
        'ber',    sprintf('commsink2/Error Rate\nCalculation'), ...
        'disp',   'simulink/Sinks/Display', ...
        'ws',     'simulink/Sinks/To Workspace');
    mod = struct('ask', sprintf('commdigbbndam3/M-PAM\nModulator\nBaseband'), ...
                 'psk', sprintf('commdigbbndpm3/M-PSK\nModulator\nBaseband'), ...
                 'qam', sprintf('commdigbbndam3/Rectangular QAM\nModulator\nBaseband'));
    dem = struct('ask', sprintf('commdigbbndam3/M-PAM\nDemodulator\nBaseband'), ...
                 'psk', sprintf('commdigbbndpm3/M-PSK\nDemodulator\nBaseband'), ...
                 'qam', sprintf('commdigbbndam3/Rectangular QAM\nDemodulator\nBaseband'));

    for e = 1:3
        esq = esquemas{e};
        E = upper(esq);
        y = 60 + (e - 1) * 150;
        pos = @(x, w) [x, y, x + w, y + 60];
        n = @(s) sprintf('%s %d-%s', s, M, E);

        fuente = [mdl '/' n('Fuente')];
        add_block('simulink/Ports & Subsystems/Subsystem', fuente, 'Position', pos(30, 90));
        Simulink.SubSystem.deleteContents(fuente);
        add_block(lib.fuente, [fuente '/Bernoulli'], 'Position', [40, 40, 130, 100], ...
            'ProbabilityOfZero', '0.5', 'SeedSource', 'Parameter', 'Seed', sprintf('semilla_%s', esq), ...
            'SampleTime', '1', 'SamplesPerFrame', num2str(bits_trama));
        add_block('simulink/Sinks/Out1', [fuente '/bits'], 'Position', [200, 62, 230, 78]);
        ph_b = get_param([fuente '/Bernoulli'], 'PortHandles');
        ph_o = get_param([fuente '/bits'], 'PortHandles');
        Simulink.connectBlocks(ph_b.Outport(1), ph_o.Inport(1));
        set_param(fuente, 'Mask', 'on', 'MaskDisplay', ...
            'disp(''Bernoulli\nBinary\nGenerator\n(p = 0.5)'')');

        add_block(mod.(esq), [mdl '/' n('MOD')], 'Position', pos(170, 90), ...
            'M', num2str(M), 'InType', 'Bit', 'Enc', 'Gray');
        add_block(lib.awgn, [mdl '/' n('AWGN')], 'Position', pos(310, 90), ...
            'NoiseMethod', 'Signal to noise ratio  (Eb/No)', 'EbNo', sprintf('EbN0_%s', esq), ...
            'BitsPerSymbol', num2str(k), 'SignalPower', '1', 'SamplesPerSymbol', '1', ...
            'RandomStream', 'mt19937ar with seed', 'Seed', sprintf('semilla_%s + 1', esq));
        add_block(dem.(esq), [mdl '/' n('DEMOD')], 'Position', pos(450, 90), ...
            'M', num2str(M), 'OutType', 'Bit', 'Dec', 'Gray');
        switch esq
            case {'ask', 'qam'}
                set_param([mdl '/' n('MOD')], 'PowType', 'Average Power', 'AvgPow', '1');
                set_param([mdl '/' n('DEMOD')], 'PowType', 'Average Power', 'AvgPow', '1');
            case 'psk'
                set_param([mdl '/' n('MOD')], 'Ph', sprintf('pi/%d', M));
                set_param([mdl '/' n('DEMOD')], 'Ph', sprintf('pi/%d', M), 'DecType', 'Hard decision');
        end
        add_block(lib.ber, [mdl '/' n('BER')], 'Position', pos(600, 90), ...
            'N', '0', 'st_delay', '0', 'cp_mode', 'Entire frame', 'PMode', 'Port', 'stop', 'off');
        add_block(lib.disp, [mdl '/' n('Display')], 'Position', [750, y - 10, 860, y + 50]);
        add_block(lib.ws, [mdl '/' n('A workspace')], 'Position', [750, y + 70, 860, y + 100], ...
            'VariableName', ['ber_' esq], 'SaveFormat', 'Array');

        po = puerto(mdl, n('Fuente'), 'Outport', 1);
        pi_ = puerto(mdl, n('BER'), 'Inport', 1);
        ybajo = y + 90;
        h = unir(mdl, n('Fuente'), 1, n('BER'), 1);
        set_param(h, 'Points', [po; po(1) + 25, po(2); po(1) + 25, ybajo; pi_(1) - 50, ybajo; ...
                                pi_(1) - 50, pi_(2); pi_]);
        conectar(mdl, n('Fuente'), 1, n('MOD'), 1, []);
        conectar(mdl, n('MOD'), 1, n('AWGN'), 1, []);
        conectar(mdl, n('AWGN'), 1, n('DEMOD'), 1, []);
        conectar(mdl, n('DEMOD'), 1, n('BER'), 2, 'cerca');
        conectar(mdl, n('BER'), 1, n('Display'), 1, 'codo');
        conectar(mdl, n('BER'), 1, n('A workspace'), 1, 'codo');
    end

    nota = Simulink.Annotation(mdl, sprintf(['Diagrama del tablero: Fuente -> MOD -> AWGN -> DEMOD -> BER (display). ' ...
        'M = 16, P_avg = 1 W, canal AWGN calibrado en Eb/No con k = 4 bits/simbolo.']));
    nota.Position = [30, 5, 860, 30];

    set_param(mdl, 'StopTime', num2str((n_tramas - 1) * bits_trama), 'SolverType', 'Fixed-step', ...
        'Solver', 'FixedStepDiscrete');
    mws = get_param(mdl, 'ModelWorkspace');
    for e = 1:3
        assignin(mws, ['EbN0_' esquemas{e}], puntos.(esquemas{e})(end));
        assignin(mws, ['semilla_' esquemas{e}], 2026 + 10 * e);
    end
    save_system(mdl, archivo_mdl);

    T = table();
    if ~ejecutar
        exportar_imagen(mdl, raiz);
        close_system(mdl, 0);
        return
    end

    datos = load(fullfile(raiz, 'results', 'ber_results.mat'), 'resultados');
    filas = {};
    for j = 1:4
        in = Simulink.SimulationInput(mdl);
        for e = 1:3
            esq = esquemas{e};
            in = in.setVariable(['EbN0_' esq], puntos.(esq)(j), 'Workspace', mdl);
            in = in.setVariable(['semilla_' esq], 2026 + 10 * e + 100 * j, 'Workspace', mdl);
        end
        out = sim(in);
        for e = 1:3
            esq = esquemas{e};
            v = out.get(['ber_' esq]);
            v = v(end, :);
            x = puntos.(esq)(j);
            r = datos.resultados(strcmp({datos.resultados.esquema}, esq) & [datos.resultados.M] == M);
            ber_script = r.ber(abs(r.EbN0_dB - x) < 1e-9);
            pb = teoria_pb(esq, M, x);
            filas(end+1, :) = {sprintf('%d-%s', M, upper(esq)), x, v(1), v(2), v(3), ...
                               ber_script, pb, v(1) / pb - 1, v(1) / ber_script - 1};
            fprintf('  %d-%s  Eb/N0 = %4.1f dB  Simulink %.3e (%d err / %.1e bits)  script %.3e  teoria %.3e\n', ...
                M, upper(esq), x, v(1), v(2), v(3), ber_script, pb);
        end
    end
    for e = 1:3
        assignin(mws, ['semilla_' esquemas{e}], 2026 + 10 * e + 100 * 4);
    end
    sim(mdl);
    exportar_imagen(mdl, raiz);
    close_system(mdl, 0);

    T = cell2table(filas, 'VariableNames', {'Esquema', 'EbN0_dB', 'BER_Simulink', 'Errores', 'Bits', ...
        'BER_script', 'Pb_teorica', 'DifRel_teoria', 'DifRel_script'});
    T = sortrows(T, {'Esquema', 'EbN0_dB'});
    writetable(T, fullfile(raiz, 'results', 'tabla_simulink.csv'));
end

function p = puerto(mdl, bloque, tipo, i)
    ph = get_param([mdl '/' bloque], 'PortHandles');
    p = get_param(ph.(tipo)(i), 'Position');
end

function conectar(mdl, b1, p1, b2, p2, forma)
    h = unir(mdl, b1, p1, b2, p2);
    po = puerto(mdl, b1, 'Outport', p1);
    pi_ = puerto(mdl, b2, 'Inport', p2);
    if ~isempty(forma) && po(2) ~= pi_(2)
        if strcmp(forma, 'cerca')
            xm = pi_(1) - 20;
        else
            xm = round((po(1) + pi_(1)) / 2);
        end
        try
            set_param(h, 'Points', [po; xm, po(2); xm, pi_(2); pi_]);
        catch
        end
    end
end

function h = unir(mdl, b1, p1, b2, p2)
    ph1 = get_param([mdl '/' b1], 'PortHandles');
    ph2 = get_param([mdl '/' b2], 'PortHandles');
    Simulink.connectBlocks(ph1.Outport(p1), ph2.Inport(p2));
    h = get_param(ph2.Inport(p2), 'Line');
    assert(h > 0, 'crear_modelo_simulink:linea', 'No se pudo conectar %s/%d -> %s/%d', b1, p1, b2, p2);
end

function exportar_imagen(mdl, raiz)
    if ~isfolder(fullfile(raiz, 'figures')), mkdir(fullfile(raiz, 'figures')); end
    print(['-s' mdl], '-dpng', '-r300', fullfile(raiz, 'figures', 'modelo_simulink.png'));
    print(['-s' mdl], '-dpdf', fullfile(raiz, 'figures', 'modelo_simulink.pdf'));
end
