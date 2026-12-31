Duel.LoadScript("msmm-later.lua")
local s,id=GetID()
local M=MSMM_LATER
s.listed_series={0x995}
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_ACTIVATE)
 e:SetCode(EVENT_FREE_CHAIN)
 e:SetCategory(CATEGORY_REMOVE)
 e:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
 e:SetTarget(s.target)
 e:SetOperation(s.operation)
 c:RegisterEffect(e)
end
function s.ban(c) return M.sgirl(c) and c:IsAbleToRemove() end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.GetFieldGroupCount(tp,LOCATION_DECK,0)>=5 and Duel.IsExistingMatchingCard(s.ban,tp,LOCATION_SZONE,0,1,nil) end
end
function s.operation(e,tp)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
 local g=Duel.SelectMatchingCard(tp,s.ban,tp,LOCATION_SZONE,0,1,1,nil)
 if #g==0 or Duel.Remove(g,POS_FACEUP,REASON_EFFECT)==0 or Duel.GetFieldGroupCount(tp,LOCATION_DECK,0)<5 then return end
 local top=Duel.GetDecktopGroup(tp,5)
 Duel.ConfirmCards(1-tp,top)
 local n=top:FilterCount(M.ritual,nil)
 local f=function(c) return c:IsMonster() and c:IsAbleToRemove() end
 if n>0 and Duel.IsExistingMatchingCard(f,tp,0,LOCATION_GRAVE,n,nil) then
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
  Duel.Remove(Duel.SelectMatchingCard(tp,f,tp,0,LOCATION_GRAVE,n,n,nil),POS_FACEUP,REASON_EFFECT)
 end
 Duel.ShuffleDeck(tp)
end
