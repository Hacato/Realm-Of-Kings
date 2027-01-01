local s,id=GetID()
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetDescription(aux.Stringid(id,0))
 e:SetCategory(CATEGORY_TOHAND|CATEGORY_SEARCH|CATEGORY_RECOVER|CATEGORY_DAMAGE|CATEGORY_DESTROY|CATEGORY_SPECIAL_SUMMON)
 e:SetType(EFFECT_TYPE_IGNITION)
 e:SetRange(LOCATION_HAND)
 e:SetCountLimit(1,id)
 e:SetCost(s.cost)
 e:SetTarget(s.tg)
 e:SetOperation(s.op)
 c:RegisterEffect(e)
end
s.listed_names={CARD_POLYMERIZATION,70245411}
s.listed_series={SET_FLUFFAL,SET_EDGE_IMP,SET_FRIGHTFUR}
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return e:GetHandler():IsAbleToGraveAsCost() end
 Duel.SendtoGrave(e:GetHandler(),REASON_COST)
end
function s.search(c) return c:IsCode(CARD_POLYMERIZATION) and c:IsAbleToHand() end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.search,tp,LOCATION_DECK,0,1,nil) end
 Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
function s.has(tp,setcode,typ)
 return Duel.IsExistingMatchingCard(function(c) return c:IsFaceup() and c:IsSetCard(setcode) and c:IsType(typ) end,tp,LOCATION_MZONE,0,1,nil)
end
function s.op(e,tp)
 local g=Duel.SelectMatchingCard(tp,s.search,tp,LOCATION_DECK,0,1,1,nil)
 if #g==0 or Duel.SendtoHand(g,nil,REASON_EFFECT)==0 then return end
 Duel.ConfirmCards(1-tp,g)
 local f=s.has(tp,SET_FLUFFAL,TYPE_MONSTER)
 local i=s.has(tp,SET_EDGE_IMP,TYPE_MONSTER)
 local fr=s.has(tp,SET_FRIGHTFUR,TYPE_FUSION)
 local v=Duel.IsExistingMatchingCard(aux.FaceupFilter(Card.IsCode,70245411),tp,LOCATION_ONFIELD,0,1,nil)
 Duel.BreakEffect()
 if f then Duel.Recover(tp,1000,REASON_EFFECT) end
 if i then Duel.Damage(1-tp,800,REASON_EFFECT) end
 if fr then
  local dg=Duel.SelectMatchingCard(tp,aux.TRUE,tp,0,LOCATION_ONFIELD,1,1,nil)
  if #dg>0 then Duel.Destroy(dg,REASON_EFFECT) end
 end
 local c=e:GetHandler()
 if v and c:IsLocation(LOCATION_GRAVE) and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and c:IsCanBeSpecialSummoned(e,0,tp,false,false) then
  Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
 end
end
