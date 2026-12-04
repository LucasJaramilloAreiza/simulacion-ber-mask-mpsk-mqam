function ebn0_dB = ebn0_requerido(curva, ber_obj, EbN0_dB)

    if nargin < 2 || isempty(ber_obj)
        ber_obj = 1e-4;
    end
    objetivo = log10(ber_obj);

    if isa(curva, 'function_handle')
        f = @(x) log10(max(curva(x), realmin)) - objetivo;
        ebn0_dB = fzero(f, [0 30]);
        return
    end

    validateattributes(EbN0_dB, {'numeric'}, {'vector', 'increasing'}, mfilename, 'EbN0_dB');
    ber = curva(:).';
    x   = EbN0_dB(:).';
    ok  = isfinite(ber) & ber > 0;
    ber = ber(ok);
    x   = x(ok);

    idx = find(ber(1:end-1) >= ber_obj & ber(2:end) < ber_obj, 1, 'first');
    if isempty(idx)
        ebn0_dB = NaN;
        return
    end
    y1 = log10(ber(idx));
    y2 = log10(ber(idx+1));
    ebn0_dB = x(idx) + (objetivo - y1) * (x(idx+1) - x(idx)) / (y2 - y1);
end
