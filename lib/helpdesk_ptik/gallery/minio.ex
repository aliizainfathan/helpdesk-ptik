defmodule HelpdeskPtik.Gallery.Minio do
  @bucket "helpdeskattachment"

  def upload(path, filename) do
    body = File.read!(path)
    ExAws.S3.put_object(@bucket, filename, body)
      |>ExAws.request()
  end
  
  def delete_file(object_key) do
    @bucket
    |> ExAws.S3.delete_object(object_key)
    |> ExAws.request()
  end

  def url(object_key) do
    case ExAws.Config.new(:s3)
     |> ExAws.S3.presigned_url(:get, @bucket, object_key) do
      {:ok, url} -> url

      {:error, _reason} -> nil
     end
  end
end
