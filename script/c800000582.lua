--Tearlaments Skyris
local s,id=GetID()
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetDescription(aux.Stringid(id,0)) e:SetCategory(CATEGORY_DESTROY|CATEGORY_SPECIAL_SUMMON|CATEGORY_DECKDES)
 e:SetType(EFFECT_TYPE_QUICK_O) e:SetCode(EVENT_FREE_CHAIN) e:SetRange(LOCATION_HAND)
 e:SetProperty(EFFECT_FLAG_CARD_TARGET) e:SetHintTiming(0,TIMINGS_CHECK_MONSTER_E)
 e:SetCountLimit(1,{id,0}) e:SetCondition(s.con) e:SetTarget(s.tg) e:SetOperation(s.op) c:RegisterEffect(e)
 local p={matfilter=Card.IsAbleToDeck,extrafil=s.extramat,extraop=s.extraop,gc=Fusion.ForcedHandler,extratg=s.extratarget}
 local e1=Effect.CreateEffect(c) e1:SetDescription(aux.Stringid(id,1)) e1:SetCategory(CATEGORY_SPECIAL_SUMMON|CATEGORY_FUSION_SUMMON)
 e1:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O) e1:SetProperty(EFFECT_FLAG_DELAY)
 e1:SetCode(EVENT_TO_GRAVE) e1:SetCountLimit(1,{id,1}) e1:SetCondition(function(e) return e:GetHandler():IsReason(REASON_EFFECT) end)
 e1:SetTarget(Fusion.SummonEffTG(p)) e1:SetOperation(Fusion.SummonEffOP(p)) c:RegisterEffect(e1)
end
s.listed_series={SET_TEARLAMENTS}
function s.con() return Duel.IsMainPhase() end
function s.filter(c,tp) return c:IsFaceup() and c:IsAttribute(ATTRIBUTE_WATER) and Duel.GetMZoneCount(tp,c)>0 end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 local c=e:GetHandler()
 if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_MZONE) and s.filter(chkc,tp) end
 if chk==0 then return c:IsCanBeSpecialSummoned(e,0,tp,false,false) and Duel.IsExistingTarget(s.filter,tp,LOCATION_MZONE,0,1,nil,tp)
 and Duel.IsPlayerCanDiscardDeck(tp,3) end
 local g=Duel.SelectTarget(tp,s.filter,tp,LOCATION_MZONE,0,1,1,nil,tp)
 Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,tp,0)
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,tp,LOCATION_HAND)
 Duel.SetOperationInfo(0,CATEGORY_DECKDES,nil,0,tp,3)
end
function s.op(e,tp)
 local c=e:GetHandler() local tc=Duel.GetFirstTarget()
 if not tc or not tc:IsRelateToEffect(e) or Duel.Destroy(tc,REASON_EFFECT)==0 then return end
 if not c:IsRelateToEffect(e) or Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 or Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)==0 then return end
 Duel.BreakEffect() Duel.DiscardDeck(tp,3,REASON_EFFECT)
end
function s.extramat(e,tp,mg) return Duel.GetMatchingGroup(Card.IsAbleToDeck,tp,LOCATION_GRAVE,0,nil) end
function s.extratarget(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return true end
 Duel.SetOperationInfo(0,CATEGORY_TODECK,e:GetHandler(),1,tp,LOCATION_HAND|LOCATION_MZONE|LOCATION_GRAVE)
end
function s.extraop(e,tc,tp,sg)
 local gg=sg:Filter(Card.IsLocation,nil,LOCATION_HAND|LOCATION_GRAVE) if #gg>0 then Duel.HintSelection(gg,true) end
 local rg=sg:Filter(Card.IsFacedown,nil) if #rg>0 then Duel.ConfirmCards(1-tp,rg) end
 Duel.SendtoDeck(sg,nil,SEQ_DECKBOTTOM,REASON_EFFECT|REASON_MATERIAL|REASON_FUSION)
 local dg=Duel.GetOperatedGroup():Filter(Card.IsLocation,nil,LOCATION_DECK)
 local ct=dg:FilterCount(Card.IsControler,nil,tp)
 if ct>0 then Duel.SortDeckbottom(tp,tp,ct) end
 if #dg>ct then Duel.SortDeckbottom(tp,1-tp,#dg-ct) end
 sg:Clear()
end
