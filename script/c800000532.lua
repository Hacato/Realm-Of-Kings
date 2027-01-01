--Demolition Detonator Heavy Contractor
--Rush-to-TCG implementation: Maren Vale
local s,id=GetID()
function s.initial_effect(c)
 c:EnableReviveLimit()
 Fusion.AddProcMix(c,true,true,800000536,800000535)
 local e1=Effect.CreateEffect(c)
 e1:SetDescription(aux.Stringid(id,0))
 e1:SetCategory(CATEGORY_TOHAND|CATEGORY_DESTROY)
 e1:SetType(EFFECT_TYPE_IGNITION)
 e1:SetRange(LOCATION_MZONE)
 e1:SetCountLimit(1,id)
 e1:SetTarget(s.tg)
 e1:SetOperation(s.op)
 c:RegisterEffect(e1)
end
s.listed_names={800000536,800000535,CARD_POLYMERIZATION}
function s.wyrm(c) return c:IsMonster() and c:IsRace(RACE_WYRM) and c:IsLevelAbove(8) and c:IsAbleToHand() end
function s.poly(c) return c:IsCode(CARD_POLYMERIZATION) and c:IsAbleToHand() end
function s.filter(c) return s.wyrm(c) or s.poly(c) end
function s.check(g,e,tp,mg) return g:FilterCount(s.wyrm,nil)<=1 and g:FilterCount(s.poly,nil)<=1 end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(aux.NecroValleyFilter(s.filter),tp,LOCATION_GRAVE,0,1,nil) and Duel.GetFieldGroupCount(tp,LOCATION_ONFIELD,0)>0 end
 Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_GRAVE)
 Duel.SetOperationInfo(0,CATEGORY_DESTROY,nil,1,tp,LOCATION_ONFIELD)
end
function s.op(e,tp)
 local g=Duel.GetMatchingGroup(aux.NecroValleyFilter(s.filter),tp,LOCATION_GRAVE,0,nil)
 if #g==0 then return end
 local sg=aux.SelectUnselectGroup(g,e,tp,1,2,s.check,1,tp,HINTMSG_ATOHAND)
 if #sg>0 and Duel.SendtoHand(sg,nil,REASON_EFFECT)>0 then
  Duel.ConfirmCards(1-tp,sg)
  Duel.BreakEffect()
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
  local dg=Duel.SelectMatchingCard(tp,aux.TRUE,tp,LOCATION_ONFIELD,0,1,1,nil)
  if #dg>0 then Duel.Destroy(dg,REASON_EFFECT) end
 end
end
