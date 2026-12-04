function [S, etiquetas, mapa] = constelacion(esquema, M, imprimir)

    if nargin < 3
        imprimir = false;
    end
    esquema = lower(char(esquema));
    mapa = gray_map(esquema, M);
    etiquetas = mapa.etiquetas;
    n = (1:M).';

    switch esquema
        case 'ask'
            S = complex(2*n - 1 - M, 0);
        case 'psk'
            S = exp(1j * (2*n - 1) * pi / M);
        case 'qam'
            LI = mapa.LI;
            LQ = mapa.LQ;
            iI = mod(n - 1, LI) + 1;
            iQ = floor((n - 1) / LI) + 1;
            S  = (2*iI - 1 - LI) + 1j * (2*iQ - 1 - LQ);
    end

    S = S / sqrt(mean(abs(S).^2));

    if imprimir
        fprintf('\nMapeo Gray %d-%s (E_prom = 1)\n', M, upper(esquema));
        fprintf('%4s  %-*s  %9s  %9s\n', 'n', max(mapa.k, 4), 'bits', 's_nI', 's_nQ');
        for i = 1:M
            fprintf('%4d  %-*s  %+9.4f  %+9.4f\n', i, max(mapa.k, 4), ...
                sprintf('%d', etiquetas(i, :)), real(S(i)), imag(S(i)));
        end
    end
end
