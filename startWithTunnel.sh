TUNNEL_PIPE="tunnel_output_pipe"
if [ -e "$TUNNEL_PIPE" ]; then
    rm "$TUNNEL_PIPE"
fi
mkfifo $TUNNEL_PIPE

docker run --rm --network=host --name cloudflared_tunnel cloudflare/cloudflared:latest \
    tunnel --protocol http2 -url http://localhost:5678 > $TUNNEL_PIPE 2>&1 &

CLOUDFLARED_PID=$!

echo "Ожидание запуска туннеля и получения URL..."



EXT_URL=$(grep -m 1 -o 'https://[-a-z0-9.]*\.trycloudflare\.com' $TUNNEL_PIPE | head -1)

if [ -z "$EXT_URL" ]; then
    echo "Не удалось получить URL. Завершение работы."
    kill $CLOUDFLARED_PID
    rm $TUNNEL_PIPE
    exit 1
fi

echo "Туннель готов. Получен URL: $EXT_URL"

docker run -d \
  --name n8n-ai-bot \
  -p 5678:5678 \
  -e WEBHOOK_URL="$EXT_URL/" \
  -v "C:\\\\Рабочий стол без OneDrive\\\\n8n\\\\n8n_data:/home/node/.n8n" \
  --restart unless-stopped \
  my-n8n-custom:v1

rm $TUNNEL_PIPE