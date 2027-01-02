--Archanean Artifact - Fire Emblem
local s,id=GetID()
function s.initial_effect(c)
 local e1=Effect.CreateEffect(c)
 e1:SetDescription(aux.Stringid(id,0))
 e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_TODECK)
 e1:SetType(EFFECT_TYPE_ACTIVATE)
 e1:SetCode(EVENT_FREE_CHAIN)
 e1:SetCountLimit(1,{id,0})
 e1:SetTarget(s.rittg)
 e1:SetOperation(s.ritop)
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetDescription(aux.Stringid(id,1))
 e2:SetCategory(CATEGORY_SEARCH+CATEGORY_TOHAND)
 e2:SetType(EFFECT_TYPE_IGNITION)
 e2:SetRange(LOCATION_GRAVE)
 e2:SetCountLimit(1,{id,1})
 e2:SetCondition(s.thcon)
 e2:SetTarget(s.thtg)
 e2:SetOperation(s.thop)
 c:RegisterEffect(e2)
end
s.listed_names={50000663,50000665}
function s.matfilter(c,tp)
 return c:IsOwner(tp) and c:IsType(TYPE_SYNCHRO) and c:IsMonster() and c:IsAbleToDeck() and c:HasLevel()
end
function s.matgroup(tp)
 return Duel.GetMatchingGroup(aux.NecroValleyFilter(s.matfilter),tp,LOCATION_MZONE|LOCATION_GRAVE,0,nil,tp)
end
function s.rescon(sg,e,tp,mg,rc)
 local lv=sg:GetSum(Card.GetLevel)
 return lv==rc:GetLevel() and Duel.GetMZoneCount(tp,sg,tp)>0,lv>rc:GetLevel()
end
function s.usable(c,rc,tp)
 return c:IsLocation(LOCATION_GRAVE) or c:IsCanBeRitualMaterial(rc,tp)
end
function s.ritfilter(c,e,tp,mg)
 if not c:IsType(TYPE_RITUAL) or not c:IsRace(RACE_WARRIOR) or not c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_RITUAL,tp,false,true,POS_FACEUP) then return false end
 local g=mg:Filter(s.usable,nil,c,tp)
 return aux.SelectUnselectGroup(g,e,tp,1,#g,function(sg,e,tp,mg) return s.rescon(sg,e,tp,mg,c) end,0)
end
function s.rittg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then
  local g=s.matgroup(tp)
  return #g>0 and Duel.IsExistingMatchingCard(s.ritfilter,tp,LOCATION_HAND,0,1,nil,e,tp,g)
 end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND)
 Duel.SetOperationInfo(0,CATEGORY_TODECK,nil,1,tp,LOCATION_MZONE|LOCATION_GRAVE)
end
function s.ritop(e,tp,eg,ep,ev,re,r,rp)
 local g=s.matgroup(tp)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local rc=Duel.SelectMatchingCard(tp,s.ritfilter,tp,LOCATION_HAND,0,1,1,nil,e,tp,g):GetFirst()
 if not rc then return end
 g=g:Filter(s.usable,nil,rc,tp)
 local mg=aux.SelectUnselectGroup(g,e,tp,1,#g,function(sg,e,tp,mg) return s.rescon(sg,e,tp,mg,rc) end,1,tp,HINTMSG_TODECK,function(sg,e,tp,mg) return s.rescon(sg,e,tp,mg,rc) end)
 if #mg==0 or not s.rescon(mg,e,tp,g,rc) then return end
 rc:SetMaterial(mg)
 local ct=#mg
 if Duel.SendtoDeck(mg,nil,SEQ_DECKSHUFFLE,REASON_EFFECT|REASON_MATERIAL|REASON_RITUAL)~=ct or mg:FilterCount(Card.IsLocation,nil,LOCATION_EXTRA)~=ct then return end
 Duel.BreakEffect()
 if Duel.SpecialSummon(rc,SUMMON_TYPE_RITUAL,tp,tp,false,true,POS_FACEUP)>0 then rc:CompleteProcedure() end
end
function s.thcon(e,tp)
 local g=Duel.GetFieldGroup(tp,LOCATION_MZONE,0)
 local c=g:GetFirst()
 return #g==1 and c:IsFaceup() and c:IsType(TYPE_RITUAL) and c:IsLevel(8)
end
function s.thfilter(c)
 return c:IsCode(50000665) and c:IsAbleToHand()
end
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil) end
 Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
function s.thop(e,tp,eg,ep,ev,re,r,rp)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
 local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil)
 if #g>0 and Duel.SendtoHand(g,nil,REASON_EFFECT)>0 then Duel.ConfirmCards(1-tp,g) end
end
