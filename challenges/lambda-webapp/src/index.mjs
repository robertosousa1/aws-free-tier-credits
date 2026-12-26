export const handler = async (event) => {
  const name = event?.queryStringParameters?.name ?? "mundo";
  return {
    statusCode: 200,
    headers: { "content-type": "text/html; charset=utf-8" },
    body: `<!doctype html><html><body style="font-family:sans-serif">
      <h1>Olá, ${name.replace(/[<>&"']/g, "")}!</h1>
      <p>Servido por AWS Lambda via Function URL em ${new Date().toISOString()}.</p>
    </body></html>`,
  };
};
