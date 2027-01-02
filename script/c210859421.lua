--Poweroid Fusion
local s,id=GetID()
function s.initial_effect(c)
 local e1=Fusion.CreateSummonEff(c,s.ffilter,nil,s.fextra,nil,nil,s.stage2,nil,nil,nil,nil,nil,nil,nil,s.extratg)
 e1:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
 c:RegisterEffect(e1)
end
s.listed_series={0x16}
function s.ffilter(c)
 return c:IsSetCard(0x16)
end
function s.fcheck(tp,sg,fc)
 return sg:FilterCount(Card.IsLocation,nil,LOCATION_DECK|LOCATION_EXTRA)<=((fc.material_count or 0)+1)
end
function s.fextra(e,tp,mg)
 local eg=Duel.GetMatchingGroup(Fusion.IsMonsterFilter(Card.IsAbleToGrave),tp,LOCATION_DECK|LOCATION_EXTRA,0,nil)
 return eg,s.fcheck
end
function s.deckcheck(e,tp)
 -- Ash can respond if the native Fusion procedure admits an actual Deck material.
 local fvalue=SUMMON_TYPE_FUSION|MATERIAL_FUSION
 local function legal(c)
  return c:IsMonster() and c:IsAbleToGrave() and c:IsCanBeFusionMaterial(nil,fvalue)
   and not c:IsImmuneToEffect(e)
 end
 local eg=Duel.GetMatchingGroup(legal,tp,LOCATION_DECK|LOCATION_EXTRA,0,nil)
 local dg=eg:Filter(Card.IsLocation,nil,LOCATION_DECK)
 if #dg==0 then return false end
 local mg=Duel.GetFusionMaterial(tp):Filter(legal,nil)
 mg:Merge(eg)
 local oldcheck,oldextra=Fusion.CheckAdditional,Fusion.ExtraGroup
 Fusion.CheckAdditional=s.fcheck
 Fusion.ExtraGroup=eg
 local result=false
 for dc in aux.Next(dg) do
  if Duel.IsExistingMatchingCard(Fusion.SummonEffFilter,tp,LOCATION_EXTRA,0,1,nil,s.ffilter,e,tp,mg,Group.FromCards(dc),tp,fvalue,false,false,POS_FACEUP) then
   result=true
   break
  end
 end
 Fusion.CheckAdditional,Fusion.ExtraGroup=oldcheck,oldextra
 return result
end
function s.extratg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return true end
 if s.deckcheck(e,tp) then Duel.SetPossibleOperationInfo(0,CATEGORY_TOGRAVE,nil,0,tp,LOCATION_DECK) end
end
function s.stage2(e,tc,tp,mg,chk)
 if chk~=2 then return end
 local e1=Effect.CreateEffect(e:GetHandler())
 e1:SetDescription(aux.Stringid(id,0))
 e1:SetType(EFFECT_TYPE_FIELD)
 e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET|EFFECT_FLAG_CLIENT_HINT)
 e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
 e1:SetTargetRange(1,0)
 e1:SetTarget(function(e,c) return not c:IsRace(RACE_MACHINE) end)
 e1:SetReset(RESET_PHASE|PHASE_END)
 Duel.RegisterEffect(e1,tp)
end
