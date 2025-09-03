# Use an official Python runtime as a parent image
FROM python:3.11-slim

# Set environment variables
ENV PYTHONDONTWRITEBYTECODE 1
ENV PYTHONUNBUFFERED 1

# Set work directory
WORKDIR /app

# Install dependencies
COPY requirements.txt /app/
RUN pip install --no-cache-dir -r requirements.txt

# Create a non-root user
RUN addgroup --system app && adduser --system --group app

# Copy project and entrypoint
COPY . /app/
COPY entrypoint.sh /app/

# Set ownership and permissions
RUN chown -R app:app /app && chmod +x /app/entrypoint.sh

# Switch to non-root user
USER app

# Collect static files
RUN SECRET_KEY=dummy-key-for-collectstatic     SOCIAL_AUTH_GOOGLE_OAUTH2_KEY=dummy-key-for-collectstatic     SOCIAL_AUTH_GOOGLE_OAUTH2_SECRET=dummy-key-for-collectstatic     STRIPE_PUBLIC_KEY=dummy-key-for-collectstatic     STRIPE_SECRET_KEY=dummy-key-for-collectstatic     python manage.py collectstatic --noinput

# Expose the port the app runs on
EXPOSE 8000

# Run the application
ENTRYPOINT ["/app/entrypoint.sh"]
CMD ["gunicorn", "rapid.wsgi:application", "--bind", "0.0.0.0:8000"]