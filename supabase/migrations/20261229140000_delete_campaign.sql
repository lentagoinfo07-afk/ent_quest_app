begin;
-- Existing qadam_mail.campaign_id cascades on deletion.
grant delete on public.qadam_campaigns to authenticated;
create policy editor_remove_campaign on public.qadam_campaigns
  for delete to authenticated using ((select public.qadam_is_editor()));

-- Delete the file through Storage only after the publication is removed.
create policy editor_remove_unlinked_news_image on storage.objects
  for delete to authenticated using (
    bucket_id='qadam-news' and (select public.qadam_is_editor())
    and not exists (
      select 1 from public.qadam_campaigns c where c.image_path=storage.objects.name
    )
  );
commit;
