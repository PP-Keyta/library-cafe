export function notFoundHandler(req, res) {
    res.status(404).json({ error: 'Not Found', path:req.originalUrl });
}

export function errorHandler(err, req, res, next) {
    console.error('Error:', err.message);
    const status =  err.status || 500;

    res.status(status).json({
        error: status === 500 ? 'Internal Server Error' : err.message, 
    });
}
