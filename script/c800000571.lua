--Labrynth of the Silver Key
--Original design: Slacker Magician; English implementation: Maren Vale
local s,id=GetID()
local CANON=800000570
local LOVELY=2347656
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetDescription(aux.Stringid(id,0))
 e:SetType(EFFECT_TYPE_IGNITION)
 e:SetRange(LOCATION_HAND)
 e:SetCategory(CATEGORY_SPECIAL_SUMMON|CATEGORY_TODECK|CATEGORY_SEARCH|CATEGORY_TOHAND)
 e:SetCountLimit(1,CANON)
 e:SetCost(s.cost)
 e:SetTarget(s.tg)
 e:SetOperation(s.op)
 c:RegisterEffect(e)
 local e2=Effect.CreateEffect(c)
 e2:SetDescription(aux.Stringid(id,1))
 e2:SetType(EFFECT_TYPE_FIELD)
 e2:SetRange(LOCATION_MZONE)
 e2:SetCode(EFFECT_TRAP_ACT_IN_HAND)
 e2:SetTargetRange(LOCATION_HAND,0)
 e2:SetProperty(EFFECT_FLAG_SET_AVAILABLE)
 e2:SetTarget(function(e,c) return c:IsNormalTrap() end)
 e2:SetValue(s.trapval)
 e2:SetCountLimit(1,{CANON,1})
 c:RegisterEffect(e2)
 local e3=e2:Clone()
 e3:SetCode(EFFECT_TRAP_ACT_IN_SET_TURN)
 e3:SetTargetRange(LOCATION_SZONE,0)
 c:RegisterEffect(e3)
end
s.listed_series={SET_LABRYNTH}
s.listed_names={LOVELY}
function s.cfilter(c) return c:IsMonster() and c:IsSetCard(SET_LABRYNTH) and c:IsAbleToDeck() end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 local c=e:GetHandler()
 if chk==0 then return not c:IsPublic() and Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_HAND,0,1,c) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONFIRM)
 local g=Duel.SelectMatchingCard(tp,s.cfilter,tp,LOCATION_HAND,0,1,1,c)
 e:SetLabelObject(g:GetFirst());g:AddCard(c)
 Duel.ConfirmCards(1-tp,g)
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,tp,LOCATION_HAND)
end
function s.stfilter(c) return c:IsSetCard(SET_LABRYNTH) and c:IsSpellTrap() and c:IsAbleToHand() end
function s.add(tp)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
 local g=Duel.SelectMatchingCard(tp,s.stfilter,tp,LOCATION_DECK,0,1,1,nil)
 if #g>0 then Duel.SendtoHand(g,nil,REASON_EFFECT);Duel.ConfirmCards(1-tp,g) end
end
function s.stats(c,at,df)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_SINGLE)
 e:SetCode(EFFECT_SET_ATTACK_FINAL)
 e:SetValue(math.max(0,at))
 e:SetReset(RESET_EVENT|RESETS_STANDARD_DISABLE)
 c:RegisterEffect(e)
 local e2=e:Clone()
 e2:SetCode(EFFECT_SET_DEFENSE_FINAL)
 e2:SetValue(math.max(0,df))
 c:RegisterEffect(e2)
end
function s.op(e,tp)
 local c=e:GetHandler()
 local tc=e:GetLabelObject()
 if not c:IsRelateToEffect(e) or not tc or not tc:IsLocation(LOCATION_HAND) or not tc:IsControler(tp) or Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
 local at,df=tc:GetAttack(),tc:GetDefense()
 local lovely=tc:IsCode(LOVELY)
 if Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)==0 or Duel.SendtoDeck(tc,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)==0 then return end
 if not tc:IsLocation(LOCATION_DECK) then return end
 local canadd=Duel.IsExistingMatchingCard(s.stfilter,tp,LOCATION_DECK,0,1,nil)
 if not canadd then s.stats(c,at,df);return end
 if lovely then
  local op=Duel.SelectOption(tp,aux.Stringid(id,2),aux.Stringid(id,3),aux.Stringid(id,4))
  if op==0 or op==2 then s.add(tp) end
  if op==1 or op==2 then s.stats(c,at,df) end
 else
  if Duel.SelectOption(tp,aux.Stringid(id,2),aux.Stringid(id,3))==0 then s.add(tp) else s.stats(c,at,df) end
 end
end
function s.trapval(e,c,re)
 if c:IsSetCard(SET_LABRYNTH) then return end
 local red=Effect.CreateEffect(e:GetHandler())
 red:SetType(EFFECT_TYPE_SINGLE)
 red:SetCode(EFFECT_TO_GRAVE_REDIRECT)
 red:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
 red:SetValue(LOCATION_REMOVED)
 red:SetReset(RESET_EVENT|(RESETS_STANDARD&~RESET_TOFIELD)|RESET_CHAIN)
 c:RegisterEffect(red,true)
end
