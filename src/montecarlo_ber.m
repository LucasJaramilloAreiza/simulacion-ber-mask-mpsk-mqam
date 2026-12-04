function res = montecarlo_ber(esquema, M, EbN0_dB, opciones)

    if nargin < 4
        opciones = struct();
    end
    op = completar(opciones, struct('simbolos_bloque', 1e5, 'min_errores', 200, ...
                                    'max_bits', 1e7, 'ber_minima', 1e-6, 'verboso', true));

    [S, ~, mapa] = constelacion(esquema, M);
    k  = mapa.k;
    es_ask = strcmpi(esquema, 'ask');
    Eb = mean(abs(S).^2) / k;
    Ns = op.simbolos_bloque;
    P  = numel(EbN0_dB);

    res = struct('esquema', lower(esquema), 'M', M, 'k', k, 'EbN0_dB', EbN0_dB(:).', ...
                 'ber', nan(1, P), 'errores', zeros(1, P), 'bits', zeros(1, P), ...
                 'N0', nan(1, P), 'sigma2_teo', nan(1, P), 'sigma2_medida', nan(1, P));

    for p = 1:P
        N0    = Eb / 10^(EbN0_dB(p) / 10);
        sigma = sqrt(N0 / 2);
        errores = 0; bits_tot = 0; suma_n2 = 0; muestras_n = 0;

        while errores < op.min_errores && bits_tot < op.max_bits
            bits = randi([0 1], 1, k * Ns);
            idx  = mapa.bits2idx(bits);
            s    = S(idx);
            if es_ask
                n = sigma * randn(Ns, 1);
            else
                n = sigma * (randn(Ns, 1) + 1j * randn(Ns, 1));
            end
            r = s + n;
            idx_hat  = detector_md(r, S);
            bits_hat = mapa.idx2bits(idx_hat);
            errores  = errores + sum(bits ~= bits_hat);
            bits_tot = bits_tot + numel(bits);
            suma_n2  = suma_n2 + sum(real(n).^2) + sum(imag(n).^2) * ~es_ask;
            muestras_n = muestras_n + Ns * (2 - es_ask);
        end

        res.errores(p) = errores;
        res.bits(p) = bits_tot;
        res.N0(p) = N0;
        res.sigma2_teo(p) = N0 / 2;
        res.sigma2_medida(p) = suma_n2 / muestras_n;
        if errores > 0
            res.ber(p) = errores / bits_tot;
        end
        if op.verboso
            fprintf('  %2d-%s  Eb/N0 = %5.1f dB  BER = %.3e  (%d errores / %.2e bits)\n', ...
                M, upper(esquema), EbN0_dB(p), res.ber(p), errores, bits_tot);
        end
        if errores == 0 || res.ber(p) < op.ber_minima
            break
        end
    end
end

function op = completar(op, defecto)
    campos = fieldnames(defecto);
    for i = 1:numel(campos)
        if ~isfield(op, campos{i})
            op.(campos{i}) = defecto.(campos{i});
        end
    end
end
